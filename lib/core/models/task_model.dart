import 'package:json_annotation/json_annotation.dart';

part 'task_model.g.dart';

@JsonSerializable()
class TaskModel {
  final int id;
  final int projectId;
  final String title;
  final String description;
  final bool isDone;
  final DateTime creationDate;
  final DateTime? lastUpdateDate;

  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    this.isDone = false,
    required this.creationDate,
    this.lastUpdateDate,
  });

  factory TaskModel.mock({
    int id = 1,
    int projectId = 1,
    String title = 'Sample Task',
    String description = 'This is a mock task description.',
    bool isDone = false,
  }) {
    return TaskModel(
      id: id,
      projectId: projectId,
      title: title,
      description: description,
      isDone: isDone,
      creationDate: DateTime.now(),
    );
  }

  TaskModel copyWith({
    int? id,
    int? projectId,
    String? title,
    String? description,
    bool? isDone,
    DateTime? creationDate,
    DateTime? lastUpdateDate,
  }) {
    return TaskModel(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      creationDate: creationDate ?? this.creationDate,
      lastUpdateDate: lastUpdateDate ?? this.lastUpdateDate,
    );
  }

  Map<String, dynamic> toJson() => _$TaskModelToJson(this);

  factory TaskModel.fromJson(Map<String, dynamic> json) => _$TaskModelFromJson(json);
}
