import 'dart:convert';
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tktts_schedule/get_background_l10n.dart';
import 'package:tktts_schedule/l10n/app_localizations.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/changed_lesson.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';

class AndroidNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static void Function(String payload)? onNotificationTap;

  static Future<void> init({bool requestPermissions = false}) async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');

    const windowsSettings = WindowsInitializationSettings(
      appName: 'Tktts Schedule',
      appUserModelId: 'com.example.tktts_schedule',
      guid: '7f8b3e10-4c2a-4b9d-8e1f-9a0b1c2d3e4f',
    );

    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Открыть расписание',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      windows: windowsSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onNotificationTap?.call(payload);
        }
      },
    );

    if (requestPermissions) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _isInitialized = true;
  }

  static Future<String?> getInitialPayload() async {
    if (Platform.isLinux) return null;
    await init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details != null && details.didNotificationLaunchApp) {
      return details.notificationResponse?.payload;
    }
    return null;
  }
  
  static Future<void> showScheduleChanged({
    required int id,
    required String title,
    required String body,
    required String name,
    required int targetId,
    required ModelType targetType,
    required (List<LessonsModel> removed, List<LessonsModel> added) changes,
    DateTime? targetDate,
    Map<String, dynamic>? input
  }) async {
    await init();
    final l10n = getBackgroundL10n(SessionInfo.instance.appSettings.localy);
    final androidDetails = AndroidNotificationDetails(
      'schedule_updates_channel',
      l10n.scheduleUpdatesChannelName,
      channelDescription: l10n.scheduleUpdatesChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );
    const windowsDetails = WindowsNotificationDetails();
    const linuxDetails = LinuxNotificationDetails(
      urgency: LinuxNotificationUrgency.normal,
    );

    final payload = jsonEncode({
      'id': targetId,
      'type': targetType.name,
      'name': name,
      'removed': changes.$1.map(
        (el) => ChangedLesson(
          name: el.couple.subject,
          start: el.call.timeStart,
          end: el.call.timeEnd,
          date: el.couple.date,
          additionalData: _getAdditionalData(el, targetType, l10n),
          type: targetType
        )
      ).toList(),
      'added': changes.$2.map(
        (el) => ChangedLesson(
          name: el.couple.subject,
          start: el.call.timeStart,
          end: el.call.timeEnd,
          date: el.couple.date,
          additionalData: _getAdditionalData(el, targetType, l10n),
          type: targetType
        )
      ).toList(),
      if (targetDate != null) 'date': targetDate.toIso8601String(),
    });

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        windows: windowsDetails,
        linux: linuxDetails
      ),
    );
  }

static String _getAdditionalData(
  LessonsModel lesson,
  ModelType type,
  AppLocalizations l10n,
) {
  return lesson.subgroups.map((subgroup) {
    final parts = <String>[
      if (lesson.subgroups.length > 1) l10n.subgroupShort(subgroup.number),
      if (type != ModelType.teacher && subgroup.teacher != null) l10n.teacherShort(subgroup.teacher!.name),
      if (type != ModelType.group) l10n.groupShort(subgroup.group.name),
      if (type != ModelType.auditory && subgroup.auditorie != null) l10n.auditoryShort(subgroup.auditorie!.name),
    ];
    return parts.join(', ');
  }).join('\n');
}
}
