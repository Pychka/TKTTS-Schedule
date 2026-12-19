import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/app_theme_type.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class DesignSettingsScreen extends StatefulWidget{
  const DesignSettingsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _DesignSettingsScreenState();
}

class _DesignSettingsScreenState extends State<DesignSettingsScreen> with WidgetsBindingObserver {
  final padding = EdgeInsets.symmetric(horizontal: 10);

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(15 - 5);
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 5,
      children: [
        Padding(
          padding: padding,
          child: Text(
            '${l10n.theme}:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        WheelPickerV2(
          borderRadius: borderRadius,
          initialValue: SessionInfo.instance.appSettings.appThemeTypeNotifier.value,
          values: [AppThemeType.blueLight, AppThemeType.blueDark, AppThemeType.system],
          onChanged: (val) {
            SessionInfo.instance.appSettings.setAppTheme(val);
          },
          fontSize: 18,
          labelBuilder: (val) => switch(val){
            AppThemeType.light => l10n.light,
            AppThemeType.dark => l10n.dark,
            AppThemeType.blueLight => l10n.lightBlue,
            AppThemeType.blueDark => l10n.darkBlue,
            AppThemeType.system => l10n.system,
          }
        ),
        Padding(
          padding: padding,
          child: Text(
            '${l10n.language}:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        WheelPickerV2<String?>(
          borderRadius: borderRadius,
          initialValue: SessionInfo.instance.appSettings.localy,
          values: ['ru', 'en', null],
          onChanged: (val) {
            SessionInfo.instance.appSettings.setlocaly(val);
          },
          fontSize: 18,
          labelBuilder: (val) => switch(val){
            null => l10n.system,
            'en' => 'English',
            'ru' => 'Русский',
            _ => val
          }
        ),
      ],
    );
  }
}