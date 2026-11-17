import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart' as context;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/models/project_model.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/project_card.dart';
import '../../cubits/projects_list_cubit.dart';
import 'projects_list_header.dart';
import '../../../../core/widgets/skeletonizer_widget.dart';

class ProjectsList extends StatelessWidget {
  const ProjectsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProjectsListCubit, ProjectsListState>(
      builder: (context, state) {
        return switch (state) {
          ProjectsListLoading() => const _LoadingProjects(),
          ProjectsListLoaded(:final projects) => projects.isEmpty ? const _EmptyList() : _LoadedProjects(projects),
          ProjectsListError(:final message) => _FailedProject(message),
        };
      },
    );
  }
}

class _EmptyList extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        24.verticalSpace,
        Image.asset(
          AppImages.noProjects,
          width: double.infinity,
          height: 300.h,
        ),
        Text(
          context.tr(AppStrings.homeNoTasks),
          style: context.textTheme.labelLarge,
        ),
      ],
    );
  }
}

class _LoadedProjects extends StatelessWidget {
  final List<ProjectModel> projects;

  const _LoadedProjects(this.projects);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12.h,
      mainAxisSize: MainAxisSize.min,
      children: [
        ProjectsListHeader(count: projects.length),
        Column(
          spacing: 8.h,
          children: projects.take(7).map((item) => ProjectCard(item: item)).toList(),
        ),
      ],
    );
  }
}

class _LoadingProjects extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SkeletonizerWidget(
      child: Column(
        spacing: 12.h,
        mainAxisSize: MainAxisSize.min,
        children: [
          const ProjectsListHeader(),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            children: List.generate(3, (_) => ProjectCard(item: ProjectModel.mock())),
          ),
        ],
      ),
    );
  }
}

class _FailedProject extends StatelessWidget {
  final String message;
  const new(this.message);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        24.verticalSpace,
        FaIcon(
          FontAwesomeIcons.circleExclamation,
          color: context.colorScheme.error,
          size: 28.sp,
        ),
        Text(
          context.tr(message),
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onErrorContainer,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
