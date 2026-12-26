import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/screens/additional/expanded_search_overlay.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/screens/additional/share_button.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/show_type.dart';

class SearchComponentV2 extends StatefulWidget {
  final List<ScheduleObject> objects;
  final bool isExpanded;
  final ValueChanged<bool> onExpandedChanged;
  final double textScale;
  final BorderRadius containerRadius;

  const SearchComponentV2({
    super.key, 
    required this.objects,
    required this.isExpanded,
    required this.onExpandedChanged,
    required this.containerRadius,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scaler = TextScaler.linear(widget.textScale);
    final textStyle = TextStyle(
      color: colors.onPrimary,
      fontWeight: FontWeight.w900,
      fontSize: scaler.scale(18),
    );
    final iconButtonStyle = theme.iconButtonTheme.style!.copyWith(
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: getAdjustedRadius(widget.containerRadius, -5))
      )
    );
    final secondIconButtonStyle = iconButtonStyle.copyWith(backgroundColor: const WidgetStatePropertyAll<Color>(Color(0x254A5E72)));
    final radius = getRadiusByScreen(15);
    final l10n = context.l10n;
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
                    final title = selected?.name ?? l10n.searchHolder;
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
              return shareButton(
                context,
                style: secondIconButtonStyle
              );
            },
          ),
          Theme(
            data: Theme.of(context).copyWith(
              splashColor: colors.primary.withAlpha(216),
              highlightColor: colors.secondary.withAlpha(216),
            ),
            child: PopupMenuButton<ShowType>(
              icon: Icon(Icons.filter_list, color: colors.onPrimary, size: scaler.scale(32)),
              tooltip: l10n.showType,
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
                    borderRadius: radius,
                    blurSigma: 4.5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Text(
                            l10n.showType,
                            style: TextStyle(
                              fontSize: scaler.scale(18),
                              fontWeight: FontWeight.w900,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                        Divider(
                          height: 1.5,
                          thickness: 0.75,
                          color: colors.onPrimary
                        ),
                        _buildGlassMenuItem(
                          popupContext,
                          ShowType.all,
                          l10n.all,
                          scaler
                        ),
                        _buildGlassMenuItem(
                          popupContext,
                          ShowType.fromToday,
                          l10n.fromToday,
                          scaler
                        ),
                        _buildGlassMenuItem(
                          popupContext,
                          ShowType.today,
                          l10n.today,
                          scaler
                        ),
                        _buildGlassMenuItem(
                          popupContext,
                          ShowType.singleDay,
                          l10n.singleDay,
                          scaler,
                          isLast: true,
                          radius: BorderRadius.only(
                            bottomLeft: radius.bottomLeft,
                            bottomRight: radius.bottomRight
                          )
                        ),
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
  
  Widget  _buildGlassMenuItem(
    BuildContext popupContext,
    ShowType value,
    String title,
    TextScaler scaler,
    {
      bool isLast = false,
      BorderRadius? radius,
    }) {
    final isSelected = SessionInfo.instance.scheduleService.showType == value;
    final buttonRadius = isLast
      ? radius ?? BorderRadius.circular(0)
      : BorderRadius.zero;
    final theme = Theme.of(popupContext);
    final colors = theme.colorScheme;
    return InkWell(
      onTap: () {
        Navigator.pop(popupContext, value);
      },
      mouseCursor: SystemMouseCursors.click,
      borderRadius: buttonRadius,
      child: Container(
        width: double.infinity,
        color:  isSelected ? colors.primary : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          title,
          textScaler: scaler,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
            color: colors.onPrimary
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
            containerRadius: widget.containerRadius,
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