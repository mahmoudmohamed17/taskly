import 'package:json_annotation/json_annotation.dart';

import '../utils/enums.dart';
import 'attachment_model.dart';
import 'task_model.dart';

part 'project_model.g.dart';

@JsonSerializable()
class ProjectModel {
  final int id;
  final String name;
  final String description;
  final ProjectCategory category;
  final List<AttachmentModel> attachments;
  final List<TaskModel> tasks;
  final DateTime creationDate;
  final DateTime? lastUpdateDate;

  new({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.attachments = const [],
    this.tasks = const [],
    required this.creationDate,
    required this.lastUpdateDate,
  });

  factory ProjectModel.mock({
    int id = 0,
    String name = 'name',
    String description = 'description',
    ProjectCategory category = ProjectCategory.other,
  }) {
    return ProjectModel(
      id: id,
      name: name,
      description: description,
      category: category,
      creationDate: DateTime.now(),
      lastUpdateDate: DateTime.now(),
    );
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) => _$ProjectModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectModelToJson(this);
}
