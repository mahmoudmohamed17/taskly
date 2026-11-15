import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/easy_localization.dart' as context;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/models/project_model.dart';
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
          ProjectsListLoading() => _buildLoading(context),
          ProjectsListLoaded(:final projects) => _buildLoaded(context, projects),
          ProjectsListError(:final message) => _buildError(context, message),
        };
      },
    );
  }

  Widget _buildLoaded(BuildContext context, List<ProjectModel> projects) {
    if (projects.isEmpty) return _empty(context);

    return Column(
      spacing: 12.h,
      mainAxisSize: MainAxisSize.min,
      children: [
        ProjectsListHeader(count: projects.length),
        Column(
          spacing: 8.h,
          children: projects
              .take(7)
              .map(
                (item) => ProjectCard(item: item),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildLoading(BuildContext context) {
    return SkeletonizerWidget(
      child: Column(
        spacing: 12.h,
        mainAxisSize: MainAxisSize.min,
        children: [
          const ProjectsListHeader(),
          ...List.generate(3, (_) => ProjectCard(item: ProjectModel.mock())),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: context.colorScheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const FaIcon(FontAwesomeIcons.lightbulb),
          Text(
            context.tr(AppStrings.homeNoTasks),
            style: context.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: context.colorScheme.error.withValues(alpha: 0.3)),
      ),
      child: Text(
        context.tr(message),
        style: context.textTheme.labelMedium?.copyWith(
          color: context.colorScheme.onErrorContainer,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
