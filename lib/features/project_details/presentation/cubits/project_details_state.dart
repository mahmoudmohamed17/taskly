part of 'project_details_cubit.dart';

sealed class ProjectDetailsState {
  const ProjectDetailsState();
}

final class ProjectDetailsLoading extends ProjectDetailsState {
  const ProjectDetailsLoading();
}

final class ProjectDetailsLoaded extends ProjectDetailsState {
  final ProjectModel project;

  const ProjectDetailsLoaded({required this.project});
}

/// Emitted when [ProjectRepository.deleteProject] succeeds, or when the watched
/// memory disappears from the DB (e.g. deleted from another screen).
/// The UI should respond by navigating back.
final class ProjectDetailsDeleted extends ProjectDetailsState {
  const ProjectDetailsDeleted();
}

final class ProjectDetailsError extends ProjectDetailsState {
  final String message;

  const ProjectDetailsError(this.message);
}
