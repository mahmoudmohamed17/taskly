// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectModel _$ProjectModelFromJson(Map<String, dynamic> json) => ProjectModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  category: $enumDecode(_$ProjectCategoryEnumMap, json['category']),
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => AttachmentModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  tasks:
      (json['tasks'] as List<dynamic>?)
          ?.map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  creationDate: DateTime.parse(json['creationDate'] as String),
  lastUpdateDate: json['lastUpdateDate'] == null
      ? null
      : DateTime.parse(json['lastUpdateDate'] as String),
);

Map<String, dynamic> _$ProjectModelToJson(ProjectModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'category': _$ProjectCategoryEnumMap[instance.category]!,
      'attachments': instance.attachments,
      'tasks': instance.tasks,
      'creationDate': instance.creationDate.toIso8601String(),
      'lastUpdateDate': instance.lastUpdateDate?.toIso8601String(),
    };

const _$ProjectCategoryEnumMap = {
  ProjectCategory.medical: 'medical',
  ProjectCategory.financial: 'financial',
  ProjectCategory.family: 'family',
  ProjectCategory.friends: 'friends',
  ProjectCategory.personal: 'personal',
  ProjectCategory.other: 'other',
};
