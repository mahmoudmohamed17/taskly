part of 'add_project_cubit.dart';

sealed class AddProjectState {
  const AddProjectState();
}

final class AddProjectInitial extends AddProjectState {
  const AddProjectInitial();
}

final class AddProjectLoading extends AddProjectState {
  const AddProjectLoading();
}

final class AddProjectSuccess extends AddProjectState {
  /// The database-generated row id of the newly created memory.
  final int projectId;

  const AddProjectSuccess({required this.projectId});
}

final class AddProjectError extends AddProjectState {
  final String message;

  const AddProjectError(this.message);
}

final class AddProjectAttachmentsEmpty extends AddProjectState {
  const AddProjectAttachmentsEmpty();
}

final class AddProjectAttachmentsLoading extends AddProjectState {
  const AddProjectAttachmentsLoading();
}

final class AddProjectAttachmentsUpdated extends AddProjectState {
  final List<ProjectAttachmentInput> attachments;

  const AddProjectAttachmentsUpdated(this.attachments);
}
