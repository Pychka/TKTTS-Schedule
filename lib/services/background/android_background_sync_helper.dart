import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:native_workmanager/native_workmanager.dart';
import 'package:tktts_schedule/session_info.dart';

class AndroidBackgroundSyncHelper {
  static const String _taskId = 'periodic-schedule-sync';

  static Future<void> schedulePeriodicSync(int minutes, {
    bool forceReplace = false,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    final validMinutes = minutes.clamp(15, 120);

    await NativeWorkManager.enqueue(
      taskId: _taskId,
      trigger: TaskTrigger.periodic(Duration(minutes: validMinutes)),
      worker: DartWorker(
        callbackId: 'sync-schedule',input: {
      'languageCode': SessionInfo.instance.appSettings.localy,
    },
      ),
      constraints: Constraints.networkRequired,
      existingPolicy: forceReplace
          ? ExistingTaskPolicy.replace
          : ExistingTaskPolicy.keep,
    );
  }
}
