import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../config/error_handler/error_handler.dart';
import '../database/app_database.dart';
import '../database/daos/projects_dao.dart';
import '../models/attachment_model.dart';
import '../models/project_model.dart';
import '../models/project_attachment_input.dart';
import '../models/task_model.dart';
import '../services/attachment_file_service.dart';
import '../utils/arabic_normalizer.dart';
import '../utils/enums.dart';
import 'project_repository.dart';

@LazySingleton(as: ProjectRepository)
class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectsDao _dao;
  final AttachmentFileService _fileService;

  ProjectRepositoryImpl(this._dao, this._fileService);

  @override
  Future<Result<int>> addAttachment({
    required int projectId,
    required ProjectAttachmentInput attachment,
  }) => _attempt(() async {
    final relativePath = await _fileService.save(attachment.file);
    try {
      return await _dao.insertAttachment(
        AttachmentsCompanion.insert(
          projectId: projectId,
          type: attachment.type,
          fileName: attachment.name,
          relativePath: relativePath,
          sizeBytes: Value(attachment.sizeBytes),
        ),
      );
    } catch (_) {
      await _fileService.delete(relativePath);
      rethrow;
    }
  }, (error) => AppError.memoryAttachmentFailed(cause: error));

  @override
  Future<Result<List<int>>> addAttachments({
    required int projectId,
    required List<ProjectAttachmentInput> attachments,
  }) => _attempt(() async {
    if (attachments.isEmpty) return <int>[];

    final savedPaths = <String>[];
    try {
      final entries = <AttachmentsCompanion>[];
      for (final attachment in attachments) {
        final relativePath = await _fileService.save(attachment.file);
        savedPaths.add(relativePath);
        entries.add(
          AttachmentsCompanion.insert(
            projectId: projectId,
            type: attachment.type,
            relativePath: relativePath,
            fileName: attachment.name,
            sizeBytes: Value(attachment.sizeBytes),
          ),
        );
      }
      return await _dao.insertManyAttachments(entries);
    } catch (_) {
      await _fileService.deleteAll(savedPaths);
      rethrow;
    }
  }, (error) => AppError.memoryAttachmentFailed(cause: error));

  @override
  Future<Result<int>> addProject({
    required String title,
    String description = '',
    required ProjectCategory category,
    String? coverImage,
  }) => _attempt(
    () => _dao.insertProject(
      ProjectsCompanion.insert(
        name: title.trim(),
        description: Value(description.trim()),
        category: category,
        coverImage: Value(coverImage),
        normalizedText: Value(_searchText(title, description)),
      ),
    ),
    (error) => AppError.memorySaveFailed(cause: error),
  );

  @override
  Future<Result<Unit>> deleteProject(int id) => _attempt(() async {
    final paths = await _dao.deleteProject(id);
    await _fileService.deleteAll(paths);
    return unit;
  }, (error) => AppError.memoryDeleteFailed(cause: error));

  @override
  Future<Result<Unit>> removeAttachment(int attachmentId) => _attempt(() async {
    final path = await _dao.deleteAttachment(attachmentId);
    if (path != null) await _fileService.delete(path);
    return unit;
  }, (error) => AppError.memoryAttachmentFailed(cause: error));

  @override
  Future<Result<Unit>> updateProject({
    required int id,
    required String title,
    required String description,
    required ProjectCategory category,
    String? coverImage,
    List<ProjectAttachmentInput> additions = const [],
    List<int> removals = const [],
  }) => _attempt(() async {
    final projectCompanion = ProjectsCompanion(
      name: Value(title.trim()),
      description: Value(description.trim()),
      category: Value(category),
      coverImage: coverImage != null ? Value(coverImage) : const Value.absent(),
      normalizedText: Value(_searchText(title, description)),
      updatedAt: Value(DateTime.now()),
    );

    // If there are no attachment changes, perform a simple project update.
    if (additions.isEmpty && removals.isEmpty) {
      await _dao.updateProject(id, projectCompanion);
      return unit;
    }

    // Atomic update with staged attachments
    final savedPaths = <String>[];
    late final List<String> removedPaths;
    try {
      final entries = <AttachmentsCompanion>[];
      for (final attachment in additions) {
        final relativePath = await _fileService.save(attachment.file);
        savedPaths.add(relativePath);
        entries.add(
          AttachmentsCompanion.insert(
            projectId: id,
            type: attachment.type,
            relativePath: relativePath,
            fileName: attachment.name,
            sizeBytes: Value(attachment.sizeBytes),
          ),
        );
      }

      removedPaths = await _dao.updateProjectWithAttachments(
        projectId: id,
        project: projectCompanion,
        additions: entries,
        removals: removals,
      );
    } catch (_) {
      await _fileService.deleteAll(savedPaths);
      rethrow;
    }
    await _fileService.deleteAll(removedPaths);
    return unit;
  }, (error) => AppError.memoryUpdateFailed(cause: error));

  @override
  Stream<Result<List<ProjectModel>>> watchProjects({ProjectCategory? category, String query = ''}) {
    return _watch(
      _dao
          .watchAll(
            category: category,
            normalizedQuery: ArabicNormalizer.normalize(query),
          )
          .map((list) => list.map(_toProject).toList()),
      (error) => AppError.storageReadFailed(cause: error),
    );
  }

  @override
  Stream<Result<ProjectModel?>> watchProject(int id) => _watch(
    _dao.watchOne(id).map((d) => d == null ? null : _toProject(d)),
    (error) => AppError.storageReadFailed(cause: error),
  );

  // ── Child Tasks Functionality ──────────────────────────────────────────────

  @override
  Future<Result<int>> addTaskItem({
    required int projectId,
    required String title,
    String description = '',
  }) => _attempt(
    () => _dao.insertTask(
      TasksCompanion.insert(
        projectId: projectId,
        title: title.trim(),
        description: Value(description.trim()),
      ),
    ),
    (error) => AppError.memorySaveFailed(cause: error),
  );

  @override
  Future<Result<Unit>> toggleTaskItem({
    required int taskId,
    required bool isDone,
  }) => _attempt(() async {
    await _dao.toggleTaskDone(taskId, isDone);
    return unit;
  }, (error) => AppError.memoryUpdateFailed(cause: error));

  @override
  Future<Result<Unit>> updateTaskItem({
    required int taskId,
    required String title,
    String description = '',
  }) => _attempt(() async {
    await _dao.updateTask(
      taskId,
      TasksCompanion(
        title: Value(title.trim()),
        description: Value(description.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return unit;
  }, (error) => AppError.memoryUpdateFailed(cause: error));

  @override
  Future<Result<Unit>> deleteTaskItem(int taskId) => _attempt(() async {
    await _dao.deleteTask(taskId);
    return unit;
  }, (error) => AppError.memoryDeleteFailed(cause: error));

  // ── Helpers ────────────────────────────────────────────────────────────────

  Future<Result<T>> _attempt<T>(Future<T> Function() action, AppError Function(Object) fallback) async {
    try {
      return Right(await action());
    } catch (error) {
      return Left(ErrorHandler.normalize(error, fallback: fallback));
    }
  }

  Stream<Result<T>> _watch<T>(Stream<T> stream, AppError Function(Object) fallback) => stream.transform(
    StreamTransformer<T, Result<T>>.fromHandlers(
      handleData: (value, sink) => sink.add(Right(value)),
      handleError: (error, _, sink) {
        final normalized = ErrorHandler.normalize(error, fallback: fallback);
        sink.add(Left(normalized));
      },
    ),
  );

  String _searchText(String title, String body) => ArabicNormalizer.normalize('$title $body');

  ProjectModel _toProject(ProjectWithDetails d) {
    final project = d.project;
    final attachments = d.attachments.map(_toAttachment).toList();
    final tasks = d.tasks.map(_toTask).toList();

    return ProjectModel(
      id: project.id,
      name: project.name,
      description: project.description ?? '',
      attachments: attachments,
      tasks: tasks,
      category: project.category,
      creationDate: project.createdAt,
      lastUpdateDate: project.updatedAt,
    );
  }

  TaskModel _toTask(TaskRow t) {
    return TaskModel(
      id: t.id,
      projectId: t.projectId,
      title: t.title,
      description: t.description,
      isDone: t.isDone,
      creationDate: t.createdAt,
      lastUpdateDate: t.updatedAt,
    );
  }

  AttachmentModel _toAttachment(AttachmentRow a) {
    return AttachmentModel(
      attachmentId: a.id,
      memoryId: a.projectId,
      fileName: a.fileName,
      type: a.type,
      sizeBytes: a.sizeBytes,
    );
  }
}
