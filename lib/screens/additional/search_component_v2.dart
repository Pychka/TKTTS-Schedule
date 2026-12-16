import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/screens/additional/expanded_search_overlay.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/screens/additional/share_button.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class SearchComponentV2 extends StatefulWidget {
  final List<ScheduleObject> objects;
  final bool isExpanded;
  final ValueChanged<bool> onExpandedChanged;
  final double textScale;

  const SearchComponentV2({
    super.key, 
    required this.objects,
    required this.isExpanded,
    required this.onExpandedChanged,
    this.textScale = 1.0,
  });

  @override
  State<SearchComponentV2> createState() => SearchComponentV2State();
}

class SearchComponentV2State extends State<SearchComponentV2> {

  final GlobalKey _barKey = GlobalKey();
  @override void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final scaler = TextScaler.linear(widget.textScale);
    final textStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      fontSize: scaler.scale(18),
    );
    final iconButtonStyle = IconButton.styleFrom(
      backgroundColor: Color(0xFF3FA2FF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15 - 6.0),
      ),
      highlightColor: const Color.fromARGB(255, 44, 171, 255),
      fixedSize: Size.square(45),
      padding: const EdgeInsets.all(6),
    );
    final secondIconButtonStyle = iconButtonStyle.copyWith(backgroundColor: const WidgetStatePropertyAll<Color>(Color(0x254A5E72)));
    return Container(
      key: _barKey,
      padding: EdgeInsets.all(scaler.scale(5)),
      child: Row(
        spacing: scaler.scale(5),
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openSearchRoute,
              child: Padding(
                padding: EdgeInsets.only(left: scaler.scale(10), top: 8, bottom: 8),
                child: ValueListenableBuilder<ScheduleObject?>(
                  valueListenable: SessionInfo.instance.scheduleService.selectedObjectNotifier,
                  builder: (context, selected, _) {
                    final title = selected?.name ?? 'Выберите из списка...';
                    return Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle,
                    );
                  },
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: SessionInfo.instance.scheduleService.selectedObjectNotifier,
            builder: (context, value, child) {
              if (value == null) return const SizedBox.shrink();
              return shareButton(context, style: secondIconButtonStyle);
            },
          ),
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: const Color.fromARGB(183, 133, 167, 199),
              highlightColor: const Color(0xB73FA2FF),
            ),
            child: PopupMenuButton<ShowType>(
              icon: Icon(Icons.filter_list, color: Colors.white, size: scaler.scale(32)),
              tooltip: 'Тип отображения',
              style: iconButtonStyle,
              menuPadding: EdgeInsets.zero,
              color: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              elevation: 0,
              initialValue: SessionInfo.instance.scheduleService.showType,
              onSelected: (ShowType type) {
                setState(() {
                  SessionInfo.instance.scheduleService.showType = type;
                });
              },
              itemBuilder: (BuildContext popupContext) => [
                PopupMenuItem<ShowType>(
                  enabled: false,
                  padding: EdgeInsets.zero,
                  child: GlassContainer(
                    blurSigma: 4.5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Text(
                            'Тип отображения',
                            style: TextStyle(
                              fontSize: scaler.scale(18),
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: Color.fromARGB(255, 3, 3, 3)),
                        _buildGlassMenuItem(popupContext, ShowType.all, "Полностью", scaler),
                        _buildGlassMenuItem(popupContext, ShowType.fromToday, "С текущего дня", scaler),
                        _buildGlassMenuItem(popupContext, ShowType.today, "Текущий день", scaler),
                        _buildGlassMenuItem(popupContext, ShowType.singleDay, "Отдельные дни", scaler, isLast: true),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget  _buildGlassMenuItem(BuildContext popupContext, ShowType value, String title, TextScaler scaler, { bool isLast = false, }) {
    final isSelected = SessionInfo.instance.scheduleService.showType == value;
    final radius = isLast
      ? BorderRadius.vertical(bottom: const Radius.circular(20))
      : BorderRadius.zero;

    return InkWell(
      onTap: () {
        Navigator.pop(popupContext, value);
      },
      borderRadius: radius,
      child: Container(
        width: double.infinity,
        color:  isSelected ? Color(0xB73FA2FF) : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          title,
          textScaler: scaler,
          style: TextStyle(
            color: Colors.white,
            fontSize: scaler.scale(16),
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
      ),
    );
  }
  
  Future<void> _openSearchRoute() async  {
    final renderBox = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    
    widget.onExpandedChanged(true);
    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black26,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (routeContext, animation, secondaryAnimation) {
          return ExpandedSearchOverlay(
            rect: offset & size,
            objects: widget.objects,
            textScale: widget.textScale,
            onExpandedChanged: widget.onExpandedChanged,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
    widget.onExpandedChanged(false);
  }

  @override
  void dispose() {
    super.dispose();
  }
}