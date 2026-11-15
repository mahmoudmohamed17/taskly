// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/home/cubits/add_project_cubit.dart' as _i388;
import '../../features/home/cubits/projects_list_cubit.dart' as _i595;
import '../../features/project_details/presentation/cubits/edit_project_cubit.dart'
    as _i872;
import '../../features/project_details/presentation/cubits/project_details_cubit.dart'
    as _i141;
import '../../features/search/cubits/search_cubit.dart' as _i51;
import '../cubits/app_flow_cubit.dart' as _i49;
import '../cubits/theme_cubit.dart' as _i525;
import '../cubits/voice_recording_cubit.dart' as _i1068;
import '../database/app_database.dart' as _i982;
import '../database/daos/projects_dao.dart' as _i369;
import '../repositories/project_repository.dart' as _i798;
import '../repositories/project_repository_impl.dart' as _i557;
import '../services/attachment_file_service.dart' as _i159;
import '../services/voice_recording_service.dart' as _i262;
import '../utils/shared_prefs_helper.dart' as _i964;
import 'modules.dart' as _i738;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final modules = _$Modules();
    gh.singleton<_i49.AppFlowCubit>(() => _i49.AppFlowCubit());
    gh.singleton<_i525.ThemeCubit>(() => _i525.ThemeCubit());
    await gh.singletonAsync<_i460.SharedPreferences>(
      () => modules.sharedPreferences,
      preResolve: true,
    );
    gh.singleton<_i982.AppDatabase>(() => modules.database);
    gh.lazySingleton<_i262.VoiceRecordingService>(
      () => _i262.VoiceRecordingService(),
    );
    gh.lazySingleton<_i159.AttachmentFileService>(
      () => _i159.AttachmentFileServiceImpl(),
    );
    gh.lazySingleton<_i964.SharedPrefsHelper>(
      () => _i964.SharedPrefsHelper(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i1068.VoiceRecordingCubit>(
      () => _i1068.VoiceRecordingCubit(gh<_i262.VoiceRecordingService>()),
    );
    gh.lazySingleton<_i369.ProjectsDao>(
      () => modules.projectsDao(gh<_i982.AppDatabase>()),
    );
    gh.lazySingleton<_i798.ProjectRepository>(
      () => _i557.ProjectRepositoryImpl(
        gh<_i369.ProjectsDao>(),
        gh<_i159.AttachmentFileService>(),
      ),
    );
    gh.factory<_i388.AddProjectCubit>(
      () => _i388.AddProjectCubit(gh<_i798.ProjectRepository>()),
    );
    gh.factory<_i595.ProjectsListCubit>(
      () => _i595.ProjectsListCubit(gh<_i798.ProjectRepository>()),
    );
    gh.factory<_i872.EditProjectCubit>(
      () => _i872.EditProjectCubit(gh<_i798.ProjectRepository>()),
    );
    gh.factory<_i141.ProjectDetailsCubit>(
      () => _i141.ProjectDetailsCubit(gh<_i798.ProjectRepository>()),
    );
    gh.factory<_i51.SearchCubit>(
      () => _i51.SearchCubit(gh<_i798.ProjectRepository>()),
    );
    return this;
  }
}

class _$Modules extends _i738.Modules {}
