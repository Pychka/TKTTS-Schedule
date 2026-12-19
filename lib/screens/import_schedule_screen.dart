import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/base_model.dart';

class ImportScheduleScreen extends StatefulWidget{
  const ImportScheduleScreen({super.key});

  @override
  State<StatefulWidget> createState() => _ImportScheduleScreenState();
}

class _ImportScheduleScreenState extends State<ImportScheduleScreen> with WidgetsBindingObserver {
  MainAxisAlignment currentValue = SessionInfo.instance.appSettings.bottomNavContentAligmentValue;
  final padding = EdgeInsets.symmetric(horizontal: 10);

  final textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Padding(
          padding: padding,
          child: Text(
            '${l10n.scheduleImport} (*.tktts):',
            style: textStyle,
          ),
        ),
        Padding(
          padding: padding,
          child: ElevatedButton.icon(
            style: Theme.of(context).iconButtonTheme.style,
            onPressed: () async {
              await import();
            },
            icon: Icon(Icons.file_open_rounded),
            label: Text(
              l10n.import
            ),
          ),
        ),
      ],
    );
  }

  Future<void> import() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['tktts'],
    );

    if (files.isNotEmpty) {
      PlatformFile picked = files.first;
      final bytes = await picked.readAsBytes(); 

      try {
        final BaseModel importedModel = await BaseModel.loadEncryptedBytes(bytes);
        await SessionInfo.instance.scheduleService.update(importedModel);
        if(mounted){
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.importedSchedule(importedModel.scheduleObject.name))),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ошибка: файл повреждён или был изменён!')),
          );
        }
      }
    }
  }
}