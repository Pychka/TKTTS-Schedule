import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tktts_schedule/date_time_to_int.dart';
import 'package:tktts_schedule/l10n/app_localizations.dart';
import 'package:tktts_schedule/screens/additional/model_card.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/share_img.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';
import 'package:tktts_schedule/ui_models/lessons_model.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class ScheduleSchareScreen extends StatefulWidget {
  final BaseModel baseModel;
  final DateTime? from;
  final bool singleDay;
  const ScheduleSchareScreen({
    super.key,
    required this.baseModel,
    this.from,
    this.singleDay = false
  });

  @override
  State<ScheduleSchareScreen> createState() => _ScheduleSchareScreenState();
}

class _ScheduleSchareScreenState extends State<ScheduleSchareScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.start,
        runAlignment: WrapAlignment.start,
        spacing: 10,
        children: [
          _getButton(
            l10n.file,
            Icons.file_copy_rounded,
            onPressed: () async {
              final fileName = '${widget.baseModel.scheduleObject.name.replaceAll(RegExp(r'[\\/:*?"<>.|]'), '_')}_${DateFormat('dd-MM-yyyy_HH-mm-ss').format(DateTime.now())}.tktts';
              if (Platform.isWindows || Platform.isLinux) {
                final bytes = await widget.baseModel.exportEncryptedBytes(
                  from: widget.from,
                  singleDay: widget.singleDay,
                );

                final Uri? savedUri = await FilePicker.saveFile(
                  dialogTitle: l10n.saveSchedule,
                  fileName: fileName,
                  bytes: bytes,
                );

                if (savedUri != null) {
                  final String outputPath = savedUri.scheme == 'file'
                      ? savedUri.toFilePath()
                      : Uri.decodeFull(savedUri.path);

                  final savedFile = File(outputPath);
                  if (!await savedFile.exists() || await savedFile.length() == 0) {
                    await savedFile.writeAsBytes(bytes, flush: true);
                  }

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.saved
                        )
                      ),
                    );
                  }
                }
              }else {
                final file = await widget.baseModel.saveEncrypted(
                  fileName,
                  from: widget.from,
                  singleDay: widget.singleDay,
                );

                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path, mimeType: 'application/tktts')],
                  ),
                );
              }

              if (context.mounted) Navigator.of(context).pop();
            }
          ),
          _getButton(
            l10n.image,
            Icons.image_rounded,
            onPressed: () async {
              final fromInt = widget.from?.toInt();
              final Map<DateTime, List<LessonsModel>> dates = widget.from == null
                  ? widget.baseModel.groupedRawLessons
                  : widget.singleDay
                      ? {widget.from!: widget.baseModel.groupedRawLessons[widget.from]!}
                      : Map.fromEntries(
                          widget.baseModel.groupedRawLessons.entries
                              .where((entry) => entry.key.toInt() >= fromInt!),
                        );
              final cardWidth = 300.0;
              final cols = dates.length < 4 ? 4 : (dates.length / 3).ceil() * 2;
              final double contentWidth = dates.length == 1
                  ? cardWidth
                  : (cardWidth * cols) + (26.0 * (cols - 1));
                  
              final capturedThemes = InheritedTheme.capture(
                from: context,
                to: null,
              );
              final widgetToCapture = ModelCard(
                scaler: const TextScaler.linear(1),
                cardWidth: cardWidth,
                showType: ShowType.all,
                maxWidth: contentWidth,
                days: dates,
                model: widget.baseModel,
              );
              final wrappedWidget  = capturedThemes.wrap(
                Localizations(
                  locale: SessionInfo.instance.appSettings.localyNotifier.value ?? Locale('ru'),
                  delegates: AppLocalizations.localizationsDelegates, 
                  child: Material(
                    type: MaterialType.transparency,
                    child: widgetToCapture
                  ),
                ),
              );
            

              await shareScheduleAsImage(
                context,
                wrappedWidget,
                width: contentWidth + 32,
              );
              
              if (!context.mounted) return;

              Navigator.of(context).pop();
            },
          ),
          _getButton(
            l10n.text,
            Icons.copy,
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                    text: widget.baseModel.copy(
                    from: widget.from,
                    singleDay: widget.singleDay
                  )
                )
              );

              if (!context.mounted) return;

              Navigator.of(context).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    l10n.scheduleCopied
                  ),
                  duration: Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          ),

        ],
        
      ),
    );
  }

  ElevatedButton _getButton(String text, IconData icon, { void Function()? onPressed }){
    return ElevatedButton(
      onPressed: onPressed,
      child: Column(
        spacing: 2.5,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 30,
          ),
          Text(text),
        ],
      )
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
