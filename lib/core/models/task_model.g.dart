// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskModel _$TaskModelFromJson(Map<String, dynamic> json) => TaskModel(
  id: (json['id'] as num).toInt(),
  projectId: (json['projectId'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  isDone: json['isDone'] as bool? ?? false,
  creationDate: DateTime.parse(json['creationDate'] as String),
  lastUpdateDate: json['lastUpdateDate'] == null
      ? null
      : DateTime.parse(json['lastUpdateDate'] as String),
);

Map<String, dynamic> _$TaskModelToJson(TaskModel instance) => <String, dynamic>{
  'id': instance.id,
  'projectId': instance.projectId,
  'title': instance.title,
  'description': instance.description,
  'isDone': instance.isDone,
  'creationDate': instance.creationDate.toIso8601String(),
  'lastUpdateDate': instance.lastUpdateDate?.toIso8601String(),
};
