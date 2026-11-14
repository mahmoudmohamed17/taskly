import 'package:drift/drift.dart';

import '../../utils/enums.dart';

@TableIndex(name: 'project_category_indx', columns: {#category})
@TableIndex(name: 'project_updated_indx', columns: {#updatedAt})
@DataClassName('ProjectRow')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  TextColumn get category => textEnum<ProjectCategory>()();
  TextColumn get coverImage => text().nullable()();
  TextColumn get normalizedText => text().withDefault(const Constant(''))(); // Used only for search
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
