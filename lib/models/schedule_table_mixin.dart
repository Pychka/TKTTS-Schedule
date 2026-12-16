import 'package:drift/drift.dart';

mixin ScheduleTableMixin on Table {
  IntColumn get id => integer()();
  TextColumn get name => text().withLength(min: 1, max: 500)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
