import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/combo_box_item.dart';
import 'package:tktts_schedule/screens/additional/combo_box.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/theme_context_ext.dart';

class UXSettingsScreen extends StatefulWidget{
  const UXSettingsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _UXSettingsScreenState();
}

class _UXSettingsScreenState extends State<UXSettingsScreen> with WidgetsBindingObserver {
  int currentValue = SessionInfo.instance.userInfo.syncIntervalMinutes;
  final padding = EdgeInsets.symmetric(horizontal: 10);

  final textStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal
  );

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(15 - 5);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.saveSearchHistory
            ),
            Switch(
              value: SessionInfo.instance.userInfo.saveRoadMap,
              onChanged: (value) async {
                await SessionInfo.instance.userInfo.changeRoadMap(value);
                if (mounted) {
                  setState(() {});
                }
              }
            )
          ],
        ),
        
      ],
    );
  }
}