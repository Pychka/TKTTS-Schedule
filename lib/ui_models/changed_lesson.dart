import 'package:tktts_schedule/ui_models/model_type.dart';

class ChangedLesson {
  String name;
  String start;
  String end;
  String additionalData;
  DateTime date;
  ModelType type;
  ChangedLesson({
    required this.name,
    required this.date,
    required this.start,
    required this.end,
    required this.additionalData,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
      'name': name,
      'start': start,
      'end': end,
      'date': date.millisecondsSinceEpoch,
      'additionalData': additionalData,
      'type': type.name,
    };

  factory ChangedLesson.fromJson(Map<String, dynamic> json) =>
    ChangedLesson(
      name: json['name'] as String,
      start: json['start'] as String,
      end: json['end'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] as int),
      additionalData: json['additionalData'] as String,
      type: ModelType.values.byName(json['type'] as String)
    );
}