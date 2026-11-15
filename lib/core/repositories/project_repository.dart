import 'package:dartz/dartz.dart';

import '../../config/error_handler/error_handler.dart';
import '../database/app_database.dart';
import '../models/task_attachment_input.dart';
import '../models/task_model.dart';
import '../utils/enums.dart';

abstract class ProjectRepository {
  // ── Project Streams / Reads ────────────────────────────────────────────────
  Stream<Result<List<TaskModel>>> watchProjects({
    ProjectCategory? category,
    String query = '',
  });

  Stream<Result<TaskModel?>> watchProject(int id);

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
  });

  Future<Result<Unit>> updateProjectWithAttachments({
    required int id,
    required String title,
    required String description,
    required ProjectCategory category,
    required List<TaskAttachmentInput> additions,
    required List<int> removals,
    String? coverImage,
  });

  Future<Result<Unit>> deleteProject(int id);

  // ── Attachments ────────────────────────────────────────────────────────────
  Future<Result<int>> addAttachment({
    required int memoryId,
    required TaskAttachmentInput attachment,
  });

  Future<Result<List<int>>> addAttachments({
    required int memoryId,
    required List<TaskAttachmentInput> attachments,
  });

  Future<Result<Unit>> removeAttachment(int attachmentId);

  // ── Child Tasks Functionality ──────────────────────────────────────────────
  Stream<Result<List<TaskRow>>> watchTasksForProject(int projectId);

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
