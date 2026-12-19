import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';

const _fileChannel = MethodChannel('tktts_schedule/file_open');

Future<void> initFileOpenHandler(List<String> args, GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey) async {
  if ((Platform.isWindows || Platform.isLinux) && args.isNotEmpty) {
    final rawArg = args.first;
    final filePath = rawArg.startsWith('file://')
        ? Uri.parse(rawArg).toFilePath()
        : rawArg;

    final file = File(filePath);
    if (await file.exists() && file.path.toLowerCase().endsWith('.tktts')) {
      final bytes = await file.readAsBytes();
      await _importBytes(bytes, scaffoldMessengerKey);
    }
  }

  if (Platform.isAndroid) {
    final Uint8List? initialBytes = await _fileChannel.invokeMethod('getInitialFile');
    if (initialBytes != null) {
      await _importBytes(initialBytes, scaffoldMessengerKey);
    }

    _fileChannel.setMethodCallHandler((call) async {
      if (call.method == 'onFileOpened' && call.arguments is Uint8List) {
        await _importBytes(call.arguments as Uint8List, scaffoldMessengerKey);
      }
    });
  }
}

Future<void> _importBytes(Uint8List bytes, GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey) async {
  final importedModel = await BaseModel.loadEncryptedBytes(
    bytes
  );
  await SessionInfo.instance.scheduleService.update(importedModel);
  
   WidgetsBinding.instance.addPostFrameCallback((_) {
    final messengerState = scaffoldMessengerKey.currentState;
    final currentContext = scaffoldMessengerKey.currentContext;
    if (messengerState == null || currentContext == null) return;

    messengerState.showSnackBar(
      SnackBar(
        content: Text(
          currentContext.l10n.importedSchedule(importedModel.scheduleObject.name),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  });
}
