import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/models/project_attachment_input.dart';
import '../../../core/repositories/project_repository.dart';
import '../../../core/utils/enums.dart';

part 'add_project_state.dart';

@injectable
class AddProjectCubit extends Cubit<AddProjectState> {
  final ProjectRepository _repo;
  final List<ProjectAttachmentInput> _selectedAttachments = [];

  AddProjectCubit(this._repo) : super(const AddProjectInitial());

  Future<void> pickAttachments() async {
    final List<PlatformFile> files = await FilePicker.pickFiles();

    if (files.isEmpty) return;

    emit(const AddProjectAttachmentsLoading());

    for (final file in files) {
      final path = file.path;
      if (path == null) continue;
      final type = AttachmentType.fromExtension(file.extension);
      if (_selectedAttachments.any((item) => item.file.path == path)) continue;
      final size = await file.length();
      _selectedAttachments.add(
        ProjectAttachmentInput(
          file: File(path),
          name: file.name,
          type: type,
          sizeBytes: size ?? 0,
        ),
      );
    }
    emit(AddProjectAttachmentsUpdated(_selectedAttachments));
  }

  Future<void> removeAttachment(ProjectAttachmentInput input) async {
    _selectedAttachments.removeWhere((item) => item == input);
    emit(AddProjectAttachmentsUpdated(_selectedAttachments));
  }

  /// Inserts a new memory and emits [AddProjectSuccess] with the generated id.
  Future<void> addProject({
    required String title,
    required String description,
    required ProjectCategory category,
    List<ProjectAttachmentInput>? attachments,
  }) async {
    emit(const AddProjectLoading());
    final result = await _repo.addProject(
      title: title,
      description: description,
      category: category,
    );
    await result.fold(
      (error) async => emit(AddProjectError(error.messageKey)),
      (id) async {
        addAttachments(id);
        _selectedAttachments.clear();
        emit(AddProjectSuccess(projectId: id));
      },
    );
  }

  Future<void> addAttachments(int memoryId) async {
    if (_selectedAttachments.isEmpty) return;

    final attachmentsResult = await _repo.addAttachments(
      projectId: memoryId,
      attachments: List.unmodifiable(_selectedAttachments),
    );

    final hasError = attachmentsResult.fold((_) => true, (_) => false);
    if (hasError) {
      attachmentsResult.fold(
        (error) => emit(AddProjectError(error.messageKey)),
        (_) {},
      );
      return;
    }
  }

  /// Attaches a file to an already-created memory.
  Future<void> addAttachment({
    required int memoryId,
    required ProjectAttachmentInput attachment,
    int sizeBytes = 0,
  }) async {
    final result = await _repo.addAttachment(
      projectId: memoryId,
      attachment: attachment,
    );
    result.fold(
      (error) => emit(AddProjectError(error.messageKey)),
      (_) {},
    );
  }

  /// Resets to [AddProjectInitial] so the form can be reused in the same session.
  void reset() {
    _selectedAttachments.clear();
    emit(const AddProjectInitial());
  }
}
