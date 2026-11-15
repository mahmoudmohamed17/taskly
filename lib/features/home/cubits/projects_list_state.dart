part of 'projects_list_cubit.dart';

sealed class ProjectsListState {
  const ProjectsListState();
}

final class ProjectsListLoading extends ProjectsListState {
  const ProjectsListLoading();
}

final class ProjectsListLoaded extends ProjectsListState {
  final List<ProjectModel> projects;
  final ProjectCategory? activeCategory;

  const ProjectsListLoaded({
    required this.projects,
    this.activeCategory,
  });
}

final class ProjectsListError extends ProjectsListState {
  final String message;

  const ProjectsListError(this.message);
}
