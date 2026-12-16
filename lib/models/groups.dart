import 'package:drift/drift.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/models/schedule_table_mixin.dart';

@DataClassName('Group', implementing: [ScheduleObject])
class Groups extends Table with ScheduleTableMixin {}