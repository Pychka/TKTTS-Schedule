import 'package:drift/drift.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/models/schedule_table_mixin.dart';

@DataClassName('Teacher', implementing: [ScheduleObject])
class Teachers extends Table with ScheduleTableMixin {}