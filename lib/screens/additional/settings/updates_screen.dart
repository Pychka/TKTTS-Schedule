import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/combo_box_item.dart';
import 'package:tktts_schedule/screens/additional/combo_box.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class UpdatesScreen extends StatefulWidget{
  const UpdatesScreen({super.key});

  @override
  State<StatefulWidget> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> with WidgetsBindingObserver {
  int currentValue = SessionInfo.instance.userInfo.syncIntervalMinutes;
  final padding = EdgeInsets.symmetric(horizontal: 10);

  final textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ComboBox(
          initialValue: SessionInfo.instance.userInfo.syncIntervalMinutes,
          values: List.generate(22, (i) => 15 + i * 5).map((e){
            int hours = e ~/ 60;
            int minutes = e % 60;
            return ComboBoxItem(
              name: '${hours > 0 ? '$hours ${l10n.hour} ' : ''}${minutes > 0 ? '$minutes ${l10n.minute}' : ''}',
              value: e
            );
          }).toList(),
          onChanged: (val) async {
            currentValue = val;
            await SessionInfo.instance.userInfo.syncIntervalMinutesValue(val);
            await StorageService.instance.saveUserInfo(SessionInfo.instance.userInfo);
          },
          borderRadius: BorderRadius.circular(15 - 5),
          baseIcon: Icons.access_time_filled_rounded,
          baseText: l10n.autoUpdate,
        ),
      ],
    );
  }
}