part of 'edit_project_cubit.dart';

sealed class EditProjectState {
  const EditProjectState();
}

final class EditProjectInitial extends EditProjectState {
  const EditProjectInitial();
}

final class EditProjectLoading extends EditProjectState {
  const EditProjectLoading();
}

final class EditProjectSuccess extends EditProjectState {
  const EditProjectSuccess();
}

final class EditAttachmentsUpdated extends EditProjectState {
  final List<AttachmentModel> keptAttachments;
  final List<ProjectAttachmentInput> selectedAttachments;

  const EditAttachmentsUpdated({
    required this.keptAttachments,
    required this.selectedAttachments,
  });
}

final class EditProjectError extends EditProjectState {
  final String message;

  const EditProjectError(this.message);
}
