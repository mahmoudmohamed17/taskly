import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/cubits/projects_list_cubit.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/project_details/presentation/cubits/edit_project_cubit.dart';
import '../../features/project_details/presentation/cubits/project_details_cubit.dart';
import '../../features/project_details/presentation/screens/edit_project_screen.dart';
import '../../features/project_details/presentation/screens/project_details_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/search/presentation/screens/voice_search_results_screen.dart';
import '../cubits/app_flow_cubit.dart';
import '../di/di.dart';
import '../models/project_model.dart';
import 'app_routes.dart';
import 'go_router_listenable_builder.dart';
import 'page_transition_builder.dart';

class AppRouter {
  /// Single GoRouter instance, created once after [getIt.allReady()].
  static final GoRouter router = _createRouter();

  static GoRouter _createRouter() {
    final AppFlowCubit appFlowCubit = getIt<AppFlowCubit>();

    return GoRouter(
      refreshListenable: GoRouterListenableBuilder(appFlowCubit.stream),
      redirect: (context, state) => appFlowCubit.resolveRedirect(state.matchedLocation),
      routes: [
        _route(
          AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        _route(
          AppRoutes.home,
          builder: (context, state) => BlocProvider(
            create: (context) => getIt<ProjectsListCubit>()..watch(),
            child: const HomeScreen(),
          ),
        ),
        _route(
          AppRoutes.search,
          builder: (context, state) => const SearchScreen(),
        ),
        _route(
          AppRoutes.voiceSearchResults,
          transition: PageTransitionType.fadeSlide,
          builder: (context, state) => const VoiceSearchResultsScreen(),
        ),
        _route(
          AppRoutes.projectDetails,
          transition: PageTransitionType.fadeSlide,
          builder: (context, state) {
            final model = state.extra as ProjectModel;

            return BlocProvider(
              create: (_) => getIt<ProjectDetailsCubit>()..watch(model.id),
              child: ProjectDetailsScreen(model: model),
            );
          },
        ),
        _route(
          AppRoutes.projectEdit,
          transition: PageTransitionType.fadeSlide,
          builder: (context, state) {
            final model = state.extra as ProjectModel;

            return BlocProvider(
              create: (_) => getIt<EditProjectCubit>(),
              child: EditProjectScreen(model: model),
            );
          },
        ),
      ],
    );
  }

  static GoRoute _route(
    String path, {
    required Widget Function(BuildContext context, GoRouterState state) builder,
    String? Function(BuildContext context, GoRouterState state)? redirect,
    List<RouteBase> routes = const [],
    PageTransitionType transition = PageTransitionType.platformAdaptive,
  }) {
    return GoRoute(
      path: path,
      redirect: redirect,
      routes: routes,
      pageBuilder: (context, state) {
        final child = builder(context, state);
        return PageTransitionBuilder.build(
          child: child,
          key: state.pageKey,
          transition: transition,
        );
      },
    );
  }
}
