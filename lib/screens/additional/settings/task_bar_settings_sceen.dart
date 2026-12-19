import 'package:material_ui/material_ui.dart';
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
    final textStyle = Theme.of(context).textTheme.bodyMedium;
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
            '${l10n.size}:',
            style: textStyle,
          ),
        ),
        WheelPickerV2(
          borderRadius: borderRadius,
          initialValue: SessionInfo.instance.appSettings.bottomNavStretchNotifier.value,
          values: [MainAxisSize.min, MainAxisSize.max],
          onChanged: (val) {
            setState(() {
              currentValue3 = val;
            });
            SessionInfo.instance.appSettings.bottomNavStretchValue = val;
          },
          fontSize: 18,
          labelBuilder: (val) => switch(val){
            MainAxisSize.min => l10n.stretchByContent,
            MainAxisSize.max => l10n.stretchByScreen,
          }
        ),
        if(currentValue3 == MainAxisSize.max)
          ...[
            Padding(
              padding: padding,
              child: Text(
                '${l10n.itemsLocation}:',
                style: textStyle,
              ),
            ),
            WheelPickerV2(
              borderRadius: borderRadius,
              initialValue: SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value,
              values: [MainAxisAlignment.start, MainAxisAlignment.center, MainAxisAlignment.end],
              onChanged: (val) {
                currentValue = val;
                SessionInfo.instance.appSettings.bottomNavContentAligmentValue = val;
              },
              fontSize: 18,
              labelBuilder: (val) => switch(val){
                MainAxisAlignment.center => l10n.center,
                MainAxisAlignment.start => l10n.left,
                MainAxisAlignment.end => l10n.right,
                _ => val.toString()
              }
            ),
          ],
          
        if(currentValue3 == MainAxisSize.min)
          ...[
            Padding(
              padding: padding,
              child: Text(
                '${l10n.location}:',
                style: textStyle,
              ),
            ),
            WheelPickerV2(
              borderRadius: borderRadius,
              initialValue: SessionInfo.instance.appSettings.bottomNavAligmentNotifier.value,
              values: [Alignment.bottomLeft, Alignment.bottomCenter, Alignment.bottomRight],
              onChanged: (val) {
                currentValue2 = val;
                SessionInfo.instance.appSettings.bottomNavAligmentValue = val;
              },
              fontSize: 18,
              labelBuilder: (val) => switch(val){
                Alignment.bottomCenter => l10n.center,
                Alignment.bottomLeft => l10n.left,
                Alignment.bottomRight => l10n.right,
                _ => val.toString()
              }
            ),
          ],
      ],
    );
  }
}