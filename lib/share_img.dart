import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

Future<void> shareScheduleAsImage(
  BuildContext context,
  Widget scheduleContent, {
  double width = 420,
}) async {
  final colors = context.colors;
  final imageBytes = await ScreenshotController().captureFromLongWidget(
    InheritedTheme.captureAll(
      context,
      Material(
        color: colors.surface,
        child: SizedBox(
          width: width,
          child: Padding(padding: const EdgeInsets.all(16), child: scheduleContent),
        ),
      ),
    ),
    constraints: BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: 0,
      maxHeight: double.infinity,
    ),
    delay: const Duration(milliseconds: 50),
    context: context,
    pixelRatio: 3.0,
  );

  final fileName = 'schedule_${DateTime.now().millisecondsSinceEpoch}.png';
  final tempFile = File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName');

  if (Platform.isWindows || Platform.isLinux) {
    try {
      if (Platform.isWindows) {
        await Pasteboard.writeImage(imageBytes);
      } else {
        await tempFile.writeAsBytes(imageBytes, flush: true);
        final isWayland = Platform.environment['XDG_SESSION_TYPE'] == 'wayland';
        if (isWayland) {
          await Process.start('sh', ['-c', 'wl-copy --type image/png < "${tempFile.path}"'], mode: ProcessStartMode.detached);
        } else {
          final res = await Process.run('xclip', ['-selection', 'clipboard', '-t', 'image/png', '-i', tempFile.path]);
          if (res.exitCode != 0) throw Exception();
        }
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Фото скопировано')));
      }
    } catch (_) {
      final uri = await FilePicker.saveFile(dialogTitle: 'Сохранить фото', fileName: fileName, bytes: imageBytes);
      if (uri != null) await File(uri.toFilePath()).writeAsBytes(imageBytes, flush: true);
    }
    return;
  }
  final file = await tempFile.writeAsBytes(imageBytes, flush: true);
  try {
    await SharePlus.instance.share(ShareParams(files: [XFile(tempFile.path, mimeType: 'image/png')]));
  } finally {
    if (await file.exists()) {
      await file.delete();
    }
  }
}
