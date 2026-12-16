import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:tktts_schedule/logic/search/is_equals_strings.dart';
import 'package:tktts_schedule/logic/search/split_and_clean.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';

class ExpandedSearchOverlay extends StatefulWidget {
  final Rect rect;
  final List<ScheduleObject> objects;
  final ValueChanged<bool> onExpandedChanged;
  final double textScale;

  const ExpandedSearchOverlay({
    required this.rect,
    required this.objects,
    required this.textScale,
    required this.onExpandedChanged,
    super.key,
  });

  @override
  State<ExpandedSearchOverlay> createState() => _ExpandedSearchOverlayState();
}

class _ExpandedSearchOverlayState extends State<ExpandedSearchOverlay> {
  List<ScheduleObject> objectsToShow = [];
  final Map<ScheduleObject, List<String>> _tokensCache = {};
  final FocusNode _focusNode = FocusNode();
  String query = "";
  final SearchController _searchController = SearchController();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    objectsToShow = widget.objects;
    query = SessionInfo.instance.scheduleService.selectedObjectNotifier.value?.name ?? "";
    _searchController.text = query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    SessionInfo.instance.scheduleService.selectedObjectNotifier.addListener(_onExternalSelection);
    SessionInfo.instance.scheduleService.currentModelNotifier.addListener(_onModelChanged);
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      final selectedObject = SessionInfo.instance.scheduleService.selectedObjectNotifier.value;
      _searchController.text = selectedObject == null ? query : selectedObject.name;
    }
  }

  List<String> _getCachedTokens(ScheduleObject obj) {
    return _tokensCache.putIfAbsent(obj, () => getClean(obj.name));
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
    return Stack(
      children: [
        Positioned(
          left: widget.rect.left,
          top: widget.rect.top,
          width: widget.rect.width,
          child: Material(
            color: Colors.transparent,
            child: GlassContainer(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(5),
                  child: Row(
                    spacing: 5,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          style: textStyle,
                          cursorColor: Colors.white,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.only(left: 10),
                            hintText: 'Выберите из списка...',
                            hintStyle: textStyle,
                            border: InputBorder.none,
                            isDense: true,
                            labelStyle: textStyle,
                          ),
                          onChanged: (value) {
                            query = value;
                            search();
                          },
                        ),
                      ),
                      ...[
                        if(_searchController.text.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: scaler.scale(24),
                            ),
                            tooltip: 'Очистить поиск',
                            style: secondIconButtonStyle,
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                query = _searchController.text;
                              });
                              search();
                            },
                          ),
                        IconButton(
                          icon: Icon(
                            Icons.arrow_upward_rounded,
                            color: Colors.white,
                            size: scaler.scale(24),
                          ),
                          tooltip: 'Свернуть результаты поиска',
                          style: secondIconButtonStyle,
                          onPressed: () => _close(),
                        ),
                      ]
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter, 
                  child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Divider(height: 1, color: Colors.white54),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: 260),
                            child: objectsToShow.isEmpty
                                ? Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      'Ничего не найдено',
                                      style: TextStyle(color: Colors.white, fontSize: scaler.scale(16)),
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    padding: EdgeInsets.symmetric(vertical: 4),
                                    itemCount: objectsToShow.length,
                                    itemBuilder: (context, index) {
                                      final group = objectsToShow[index];
                                      return ListTile(
                                        dense: true,
                                        splashColor: const Color(0x663FA2FF),
                                        title: MouseRegion(
                                          cursor: SystemMouseCursors.click,
                                            child: GestureDetector(
                                              onLongPressStart: (details) => 
                                                _showContextMenu(context, details.globalPosition, group)
                                              ,
                                              child: Text(
                                                group.name,
                                                textScaler: scaler,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            )
                                        ),
                                        contentPadding: EdgeInsetsDirectional.only(start: 16.0, end: 5),
                                        trailing: IconButton(
                                          iconSize: scaler.scale(18),
                                          onPressed: () async {
                                            await SessionInfo.instance.userInfo.addFavorite(group);
                                            if (mounted) {
                                              setState(() {});
                                            }
                                            search();
                                          },
                                          style: IconButton.styleFrom(
                                            iconSize: scaler.scale(24)
                                          ),
                                          tooltip: 'Добавить в избранное',
                                          icon: _getFavoriteIcon(group),
                                        ),
                                        onTap: () async {
                                          _close();
                                          await SessionInfo.instance.scheduleService.uploadSchedule(object: group);
                                        },
                                      );
                                    },
                                  ),
                          ),
                        ],
                      )
                ),
              ],
            )
            )
          ),
        ),
      ],
    );
  }

  void _close(){
    widget.onExpandedChanged(false);
    _focusNode.unfocus();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  
  Icon _getFavoriteIcon(ScheduleObject obj){
    final any = SessionInfo.instance.userInfo.isFavorite(obj);
    return Icon(
      any ? Icons.favorite_sharp
          : Icons.favorite_outline,
      color:
        any ? Color(0xEFff0284)
        : Colors.grey
      );
  }
  
  void search(){
    final List<({ScheduleObject obj, double score})> scoredData = [];

    if (query.isEmpty) {
      widget.objects.sort(SessionInfo.instance.scheduleService.compareObjects);
      setState(() => objectsToShow = widget.objects);
      return;
    } else {
      final queryTokens = getClean(query);
      for (final so in widget.objects) {
        final score = isEqualsString(
          so.name,
          query,
          first: _getCachedTokens(so),
          second: queryTokens,
        );
        if (score >= 0.7) {
          scoredData.add((obj: so, score: score));
        }
      }
    }

    scoredData.sort((a, b) {
      final scoreDiff = b.score.compareTo(a.score);
      if (scoreDiff != 0) return scoreDiff;
      
      return SessionInfo.instance.scheduleService.compareObjects(a.obj, b.obj);
    });

    setState(() => objectsToShow = scoredData.map((e) => e.obj).toList());
  }

  void _onModelChanged() {
    final newName = SessionInfo.instance.scheduleService.currentModelNotifier.value?.object.scheduleObject.name ?? '';
    if (query != newName) {
      _searchController.text = newName;
      query = newName;
      search();
    }
  }

  void _onExternalSelection() {
    final selected = SessionInfo.instance.scheduleService.selectedObjectNotifier.value;
    final newName = selected?.name ?? "";

    if (query != newName || _searchController.text != newName) {
      _searchController.text = newName;
      query = newName;
      search();
    }
  }


 @override
  void didUpdateWidget(covariant ExpandedSearchOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
     if (oldWidget.objects != widget.objects) {
      _tokensCache.clear();
      if (query.isEmpty) {
        setState(() => objectsToShow = widget.objects);
      } else {
        search();
      }
    }
  }
  Future<void> _showContextMenu(BuildContext context, Offset globalPosition, ScheduleObject scheduleObject) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final navItems = SessionInfo.instance.appSettings.navItems;
    final modelType = scheduleObject.getModelType();
    final isPinned = navItems?.any(
        (el) => el.obj?.id == scheduleObject.id && el.obj?.type == modelType,
      ) ??
      false;
    final result = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      menuPadding: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      items: [
        PopupMenuItem<String>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: Builder(
            builder: (popupContext) => GlassContainer(
              blurSigma: 4.5,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Text(
                      'Действия',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: Colors.white),
                  _buildGlassContextItem(
                    popupContext,
                    isPinned ? 'unpin' : 'pin',
                    isPinned ? 'Открепить' : 'Закрепить',
                    icon: isPinned ? Symbols.keep_off_rounded : Symbols.keep_rounded,
                    textColor: isPinned ? Colors.redAccent : Colors.white,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    if(navItems == null) return;
    final navItem = navItems.firstWhereOrNull((x) => x.obj?.id == scheduleObject.id && x.obj?.type == modelType);
    if (result == 'pin' && mounted) {
      SessionInfo.instance.insert(
        NavItem(
          baseIcon: scheduleObject.getBaseIcon(),
          activeIcon: scheduleObject.getActiveIcon(),
          obj: RoadMap(
            id: scheduleObject.id,
            type: modelType,
            showType: SessionInfo.instance.userInfo.showType,
            name: scheduleObject.name,
          ),
        ),
        navItems.length
      );
    }
    if (result == 'unpin' && mounted && navItem != null) {
      SessionInfo.instance.removeNavItem(navItem);
    }
  }

  Widget _buildGlassContextItem(
    BuildContext popupContext,
    String value,
    String title, {
    IconData? icon,
    Color textColor = Colors.white,
    bool isLast = false,
  }) {
    final radius = BorderRadius.vertical(
      bottom: isLast ? const Radius.circular(15) : Radius.zero,
    );

    return InkWell(
        onTap: () => Navigator.pop(popupContext, value),
        borderRadius: radius,
        splashColor: const Color.fromARGB(183, 133, 167, 199),
        highlightColor: const Color(0xB73FA2FF),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              if (icon != null) IconTheme(
                data: const IconThemeData(opacity: 1.0),
                child: Icon(
                  icon,
                  color: textColor,
                  size: 20,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _searchController.dispose();
    SessionInfo.instance.scheduleService.selectedObjectNotifier.removeListener(_onExternalSelection);
    SessionInfo.instance.scheduleService.currentModelNotifier.removeListener(_onModelChanged);
    super.dispose();
  }
}
