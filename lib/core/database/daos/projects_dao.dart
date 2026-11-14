import 'package:drift/drift.dart';

import '../../utils/enums.dart';
import '../app_database.dart';
import '../tables/attachments_table.dart';
import '../tables/projects_table.dart';
import '../tables/tasks_table.dart';

part 'projects_dao.g.dart';

/// A project row together with its child tasks and attachments.
class ProjectWithDetails {
  final ProjectRow project;
  final List<TaskRow> tasks;
  final List<AttachmentRow> attachments;

  const ProjectWithDetails({
    required this.project,
    this.tasks = const [],
    this.attachments = const [],
  });
}

class _Acc {
  _Acc(this.project);

  final ProjectRow project;
  final Map<int, TaskRow> tasks = {};
  final Map<int, AttachmentRow> attachments = {};
}

@DriftAccessor(tables: [Tasks, Attachments, Projects])
class ProjectsDao extends DatabaseAccessor<AppDatabase> with _$ProjectsDaoMixin {
  ProjectsDao(super.db);

  // ───────────────────────── Reads ─────────────────────────

  Stream<List<ProjectWithDetails>> watchAll({
    ProjectCategory? category,
    String normalizedQuery = '',
  }) {
    final filters = <Expression<bool>>[
      if (category != null) projects.category.equalsValue(category),
      if (normalizedQuery.isNotEmpty) projects.normalizedText.contains(normalizedQuery),
    ];
    return _watchJoined(filters);
  }

  Stream<ProjectWithDetails?> watchOne(int id) {
    return _watchJoined([projects.id.equals(id)]).map(
      (list) => list.isEmpty ? null : list.first,
    );
  }

  Future<ProjectWithDetails?> getOne(int id) async {
    final list = await _getJoined([projects.id.equals(id)]);
    return list.isEmpty ? null : list.first;
  }

  Stream<List<ProjectWithDetails>> _watchJoined(List<Expression<bool>> filters) {
    final query = select(projects).join([
      leftOuterJoin(tasks, tasks.projectId.equalsExp(projects.id)),
      leftOuterJoin(attachments, attachments.projectId.equalsExp(projects.id)),
    ]);
    if (filters.isNotEmpty) {
      query.where(filters.reduce((a, b) => a & b));
    }
    query.orderBy([OrderingTerm.desc(projects.updatedAt)]);
    return query.watch().map(_group);
  }

  Future<List<ProjectWithDetails>> _getJoined(List<Expression<bool>> filters) async {
    final query = select(projects).join([
      leftOuterJoin(tasks, tasks.projectId.equalsExp(projects.id)),
      leftOuterJoin(attachments, attachments.projectId.equalsExp(projects.id)),
    ]);
    if (filters.isNotEmpty) {
      query.where(filters.reduce((a, b) => a & b));
    }
    query.orderBy([OrderingTerm.desc(projects.updatedAt)]);
    final rows = await query.get();
    return _group(rows);
  }

  List<ProjectWithDetails> _group(List<TypedResult> rows) {
    final map = <int, _Acc>{}; // maintains insertion order (order by updatedAt desc)

    for (final row in rows) {
      final project = row.readTable(projects);
      final acc = map.putIfAbsent(project.id, () => _Acc(project));

      final task = row.readTableOrNull(tasks);
      if (task != null) acc.tasks[task.id] = task;

      final attachment = row.readTableOrNull(attachments);
      if (attachment != null) acc.attachments[attachment.id] = attachment;
    }

    return [
      for (final a in map.values)
        ProjectWithDetails(
          project: a.project,
          tasks: a.tasks.values.toList(),
          attachments: a.attachments.values.toList(),
        ),
    ];
  }

  // ───────────────────────── Projects ─────────────────────────

  Future<int> insertProject(ProjectsCompanion entry) => into(projects).insert(entry);

  Future<void> updateProject(int id, ProjectsCompanion change) =>
      (update(projects)..where((p) => p.id.equals(id))).write(change);

  /// Applies a project edit and its attachment changes in one database transaction.
  /// Returns paths for removed attachments so the repository can delete the files.
  Future<List<String>> updateProjectWithAttachments({
    required int projectId,
    required ProjectsCompanion project,
    required List<AttachmentsCompanion> additions,
    required List<int> removals,
  }) => transaction(() async {
    final removedPaths = <String>[];
    for (final attachmentId in removals) {
      final row = await (select(attachments)..where((a) => a.id.equals(attachmentId))).getSingleOrNull();
      if (row == null || row.projectId != projectId) continue;
      removedPaths.add(row.relativePath);
      await (delete(attachments)..where((a) => a.id.equals(attachmentId))).go();
    }

    await updateProject(projectId, project);
    for (final entry in additions) {
      await into(attachments).insert(entry);
    }
    return removedPaths;
  });

  /// Deletes a project and returns the relative paths of its attachments for file cleanup.
  /// Child tasks and attachments are automatically deleted by SQLite due to ON DELETE CASCADE.
  Future<List<String>> deleteProject(int id) {
    return transaction(() async {
      final paths = await (select(attachments)..where((a) => a.projectId.equals(id))).map((a) => a.relativePath).get();
      await (delete(projects)..where((p) => p.id.equals(id))).go();
      return paths;
    });
  }

  // ───────────────────────── Attachments ─────────────────────────

  Future<int> insertAttachment(AttachmentsCompanion entry) {
    return transaction(() async {
      final id = await into(attachments).insert(entry);
      await _touchProject(entry.projectId.value);
      return id;
    });
  }

  Future<List<int>> insertManyAttachments(List<AttachmentsCompanion> entries) {
    return transaction(() async {
      if (entries.isEmpty) return <int>[];

      final projectIds = <int>{};
      final ids = <int>[];
      for (final entry in entries) {
        ids.add(await into(attachments).insert(entry));
        projectIds.add(entry.projectId.value);
      }
      for (final projectId in projectIds) {
        await _touchProject(projectId);
      }
      return ids;
    });
  }

  /// Returns the removed file's relative path (or null if not found).
  Future<String?> deleteAttachment(int id) {
    return transaction(() async {
      final row = await (select(attachments)..where((a) => a.id.equals(id))).getSingleOrNull();
      if (row == null) return null;

      await (delete(attachments)..where((a) => a.id.equals(id))).go();
      await _touchProject(row.projectId);
      return row.relativePath;
    });
  }

  // ───────────────────────── Tasks ─────────────────────────

  Future<int> insertTask(TasksCompanion entry) {
    return transaction(() async {
      final id = await into(tasks).insert(entry);
      await _touchProject(entry.projectId.value);
      return id;
    });
  }

  Future<void> updateTask(int id, TasksCompanion change) {
    return transaction(() async {
      final task = await (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (task == null) return;

      await (update(tasks)..where((t) => t.id.equals(id))).write(change);
      await _touchProject(task.projectId);
    });
  }

  Future<void> toggleTaskDone(int id, bool isDone) {
    return updateTask(
      id,
      TasksCompanion(
        isDone: Value(isDone),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTask(int id) {
    return transaction(() async {
      final task = await (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (task == null) return;

      await (delete(tasks)..where((t) => t.id.equals(id))).go();
      await _touchProject(task.projectId);
    });
  }

  Stream<List<TaskRow>> watchTasksForProject(int projectId) {
    return (select(tasks)
          ..where((t) => t.projectId.equals(projectId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  // ───────────────────────── Helpers ─────────────────────────

  Future<void> _touchProject(int projectId) => updateProject(
    projectId,
    ProjectsCompanion(updatedAt: Value(DateTime.now())),
  );
}
