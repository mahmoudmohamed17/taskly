import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../config/error_handler/error_handler.dart';
import '../../../../core/models/project_model.dart';
import '../../../../core/repositories/project_repository.dart';

part 'project_details_state.dart';

@injectable
class ProjectDetailsCubit extends Cubit<ProjectDetailsState> {
  final ProjectRepository _repo;

  StreamSubscription<Result<ProjectModel?>>? _sub;

  ProjectDetailsCubit(this._repo) : super(const ProjectDetailsLoading());

  /// Starts watching a single memory by [id].
  /// Emits [ProjectDetailsDeleted] if the memory is removed from elsewhere.
  void watch(int id) {
    _sub?.cancel();
    emit(const ProjectDetailsLoading());

    _sub = _repo.watchProject(id).listen(
      (result) {
        if (isClosed) return;
        result.fold(
          (error) => emit(ProjectDetailsError(error.messageKey)),
          (model) {
            if (model == null) {
              emit(const ProjectDetailsDeleted());
            } else {
              emit(ProjectDetailsLoaded(project: model));
            }
          },
        );
      },
    );
  }

  /// Permanently deletes the memory and all its attachments.
  Future<void> deleteMemory(int id) async {
    final result = await _repo.deleteProject(id);
    result.fold(
      (error) => emit(ProjectDetailsError(error.messageKey)),
      (_) => emit(const ProjectDetailsDeleted()),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
