import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/combo_box_item.dart';
import 'package:tktts_schedule/screens/additional/combo_box.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class TaskBarSettingsScreen extends StatefulWidget{
  const TaskBarSettingsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _TaskBarSettingsScreenState();
}

class _TaskBarSettingsScreenState extends State<TaskBarSettingsScreen> with WidgetsBindingObserver {
  MainAxisAlignment currentValue = SessionInfo.instance.appSettings.bottomNavContentAligmentValue;
  Alignment currentValue2 = SessionInfo.instance.appSettings.bottomNavAligmentValue;
  MainAxisSize currentValue3 = SessionInfo.instance.appSettings.bottomNavStretchValue;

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
          initialValue: SessionInfo.instance.appSettings.bottomNavStretchNotifier.value,
          values: [
            ComboBoxItem(
              name: l10n.stretchByContent,
              value: MainAxisSize.min
            ),
            ComboBoxItem(
              name: l10n.stretchByScreen,
              value: MainAxisSize.max
            ),
          ],
          onChanged: (val){
            setState(() {
              currentValue3 = val;
            });
            SessionInfo.instance.appSettings.bottomNavStretchValue = val;
          },
          borderRadius: borderRadius,
          baseIcon: Icons.open_in_full_rounded,
          baseText: l10n.size,
        ),
        if(currentValue3 == MainAxisSize.max)
          ComboBox(
            initialValue: SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value,
            values: [
              ComboBoxItem(
                name: l10n.left,
                value: MainAxisAlignment.start
              ),
              ComboBoxItem(
                name: l10n.center,
                value: MainAxisAlignment.center
              ),
              ComboBoxItem(
                name: l10n.right,
                value: MainAxisAlignment.end
              ),
            ],
            onChanged: (val){
              setState(() {
                currentValue = val;
              });
              SessionInfo.instance.appSettings.bottomNavContentAligmentValue = val;
            },
            borderRadius: borderRadius,
            baseIcon: Icons.swap_horiz_rounded,
            baseText: l10n.itemsLocation,
          ),
          
        if(currentValue3 == MainAxisSize.min)
          ComboBox(
            initialValue: SessionInfo.instance.appSettings.bottomNavAligmentNotifier.value,
            values: [
              ComboBoxItem(
                name: l10n.left,
                value: Alignment.bottomLeft
              ),
              ComboBoxItem(
                name: l10n.center,
                value: Alignment.bottomCenter
              ),
              ComboBoxItem(
                name: l10n.right,
                value: Alignment.bottomRight
              ),
            ],
            onChanged: (val){
              setState(() {
                currentValue2 = val;
              });
              SessionInfo.instance.appSettings.bottomNavAligmentValue = val;
            },
            borderRadius: borderRadius,
            baseIcon: Icons.swap_horiz_rounded,
            baseText: l10n.location,
          ),
      ],
    );
  }
}