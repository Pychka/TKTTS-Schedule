import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/screens/additional/search_component_v2.dart';
import 'package:tktts_schedule/screens/additional/wheel_picker_v2.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/receipt_type.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class ScheduleMenuHeader extends StatefulWidget{
  const ScheduleMenuHeader({
    super.key
  });

  @override
  State<StatefulWidget> createState() => _ScheduleMenuHeaderState();
}

class _ScheduleMenuHeaderState extends State<ScheduleMenuHeader> with WidgetsBindingObserver {
  bool _isSearchExpanded = false;
  late ColorScheme colors;
  BorderRadius radius = getAdjustedRadius(getRadiusByScreen(15), - 8);

  @override
  Widget build(BuildContext context) {
    colors = Theme.of(context).colorScheme;
    final searchBar = getSearch();
    final bottomContent = AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: _isSearchExpanded ? SizedBox.shrink() : ListenableBuilder(
        listenable: Listenable.merge([
          SessionInfo.instance.scheduleService.selectedDateNotifier,
          SessionInfo.instance.scheduleService.showTypeNotifier,
          SessionInfo.instance.scheduleService.currentModelNotifier,
        ]),
        builder: (context, child) {
          final model = SessionInfo.instance.scheduleService.currentModelNotifier.value;
          final showType = SessionInfo.instance.scheduleService.showTypeNotifier.value;
          final date = SessionInfo.instance.scheduleService.selectedDateNotifier.value;
          if(model == null) {
            return const SizedBox.shrink();
          }
          final dates = model.object.groupedRawLessons.keys.toList();
          return Column(
            children: [
              if(showType == ShowType.singleDay && dates.isNotEmpty) ...[
                Divider(
                  color: colors.onPrimary,
                  thickness: 0.8,
                  height: 1.6,
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 1),
                  child: WheelPickerV2<DateTime>(
                    borderRadius: getAdjustedRadius(radius, 1),
                    textScale: 0.8,
                    initialValue: date ?? model.object.groupedRawLessons.keys.first,
                    values: model.object.groupedRawLessons.keys.toList(),
                    fontSize: 20,
                    baseTextColor: colors.onPrimary,
                    onChanged: (value) {
                      SessionInfo.instance.scheduleService.selectedDate = value;
                    },
                    labelBuilder: (value) => DateFormat('dd E').format(value)
                  ),
                ),
              ],
              if(model.receiptType == ReceiptType.db) ...[
                Divider(
                  color: Color(0xFFFFFFFF),
                  thickness: 0.8,
                  height: 1.6,
                ),
                Padding(
                  padding: EdgeInsetsGeometry.symmetric(vertical: 4),
                  child: Text(
                    'Расписание актуально с ${DateFormat('dd.MM.yyyy HH:mm').format(model.object.scheduleObject.updatedAt)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFFFFF)
                    ),
                  ),
                )
              ]
            ],
          );
        }
      ),
    );
    return AnimatedOpacity(
      opacity: _isSearchExpanded ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: IgnorePointer(
        ignoring: _isSearchExpanded,
        child: GlassContainer(
          borderRadius: radius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              searchBar,
              bottomContent,
            ],
          ),
        ),
      ),
    );
  }

  SearchComponentV2 getSearch() => SearchComponentV2(
    isExpanded: _isSearchExpanded,
    onExpandedChanged: (expanded) {
      setState(() {
        _isSearchExpanded = expanded;
      });
    },
    objects: SessionInfo.instance.scheduleService.objects,
  );
}