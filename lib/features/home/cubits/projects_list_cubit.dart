import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../config/error_handler/error_handler.dart';
import '../../../core/models/project_model.dart';
import '../../../core/repositories/project_repository.dart';
import '../../../core/utils/enums.dart';

part 'projects_list_state.dart';

@injectable
class ProjectsListCubit extends Cubit<ProjectsListState> {
  final ProjectRepository _repo;
  StreamSubscription<Result<List<ProjectModel>>>? _sub;

  ProjectsListCubit(this._repo) : super(const ProjectsListLoading());

  /// Starts watching memories, optionally filtered by [category].
  /// Safe to call multiple times — cancels any previous subscription first.
  void watch({ProjectCategory? category}) {
    _sub?.cancel();
    emit(const ProjectsListLoading());

    _sub = _repo.watchProjects(category: category).listen((result) {
      result.fold(
        (error) => emit(ProjectsListError(error.messageKey)),
        (list) => emit(ProjectsListLoaded(projects: list, activeCategory: category)),
      );
    });
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
