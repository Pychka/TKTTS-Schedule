import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/app_theme_type.dart';
import 'package:tktts_schedule/combo_box_item.dart';
import 'package:tktts_schedule/screens/additional/combo_box.dart';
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        ComboBox(
          initialValue: SessionInfo.instance.appSettings.appThemeTypeNotifier.value,
          values: [
            ComboBoxItem(
              name: l10n.lightBlue,
              value: AppThemeType.blueLight
            ),
            ComboBoxItem(
              name: l10n.darkBlue,
              value: AppThemeType.blueDark
            ),
            ComboBoxItem(
              name: l10n.system,
              value: AppThemeType.system
            ),
          ],
          onChanged: (val){
            SessionInfo.instance.appSettings.setAppTheme(val);
          },
          borderRadius: borderRadius,
          baseIcon: Icons.brush,
          baseText: l10n.theme,
        ),
        ComboBox(
          initialValue: SessionInfo.instance.appSettings.localy,
          values: [
            ComboBoxItem(
              name: 'Русский',
              value: 'ru',
            ),
            ComboBoxItem(
              name: 'English',
              value: 'en'
            ),
            ComboBoxItem(
              name: l10n.system,
              value: null
            ),
          ],
          onChanged: (val){
            SessionInfo.instance.appSettings.setlocaly(val);
          },
          borderRadius: borderRadius,
          baseIcon: Icons.language_rounded,
          baseText: l10n.language,
        ),
      ],
    );
  }
}