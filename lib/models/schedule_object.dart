import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';

abstract class ScheduleObject {
  DateTime get updatedAt;
  String get name;
  int get id;
}

extension ScheduleObjectX on ScheduleObject {
  ModelType getModelType() => switch (this) {
    Group() => ModelType.group,
    Auditory() => ModelType.auditory,
    Teacher() => ModelType.teacher,
    _ => throw UnimplementedError('Unknown ScheduleObject: $runtimeType'),
  };

  IconData getBaseIcon() => switch (this) {
    Group() => Icons.group_outlined,
    Auditory() => Icons.door_back_door_outlined,
    Teacher() => Icons.person_outlined,
    _ => throw UnimplementedError('Unknown ScheduleObject: $runtimeType'),
  };

  IconData getActiveIcon() => switch (this) {
    Group() => Icons.group_rounded,
    Auditory() => Icons.door_back_door_rounded,
    Teacher() => Icons.person_rounded,
    _ => throw UnimplementedError('Unknown ScheduleObject: $runtimeType'),
  };
}