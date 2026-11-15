import 'package:dartz/dartz.dart';

import '../../config/error_handler/error_handler.dart';
import '../models/project_model.dart';
import '../models/project_attachment_input.dart';
import '../utils/enums.dart';

abstract class ProjectRepository {
  // ── Project Streams / Reads ────────────────────────────────────────────────
  Stream<Result<List<ProjectModel>>> watchProjects({
    ProjectCategory? category,
    String query = '',
  });

  Stream<Result<ProjectModel?>> watchProject(int id);

  // ── Project Writes ─────────────────────────────────────────────────────────
  Future<Result<int>> addProject({
    required String title,
    String description = '',
    required ProjectCategory category,
    String? coverImage,
  });

  Future<Result<Unit>> updateProject({
    required int id,
    required String title,
    required String description,
    required ProjectCategory category,
    String? coverImage,
    List<ProjectAttachmentInput> additions = const [],
    List<int> removals = const [],
  });

  Future<Result<Unit>> deleteProject(int id);

  // ── Attachments ────────────────────────────────────────────────────────────
  Future<Result<int>> addAttachment({
    required int projectId,
    required ProjectAttachmentInput attachment,
  });

  Future<Result<List<int>>> addAttachments({
    required int projectId,
    required List<ProjectAttachmentInput> attachments,
  });

  Future<Result<Unit>> removeAttachment(int attachmentId);

  // ── Child Tasks Mutations ──────────────────────────────────────────────────
  Future<Result<int>> addTaskItem({
    required int projectId,
    required String title,
    String description = '',
  });

  Future<Result<Unit>> toggleTaskItem({
    required int taskId,
    required bool isDone,
  });

  Future<Result<Unit>> updateTaskItem({
    required int taskId,
    required String title,
    String description = '',
  });

  Future<Result<Unit>> deleteTaskItem(int taskId);
}
