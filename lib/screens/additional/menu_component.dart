import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/get_screen_radii.dart';
import 'package:tktts_schedule/get_size.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/models/schedule_object.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/glass_container.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';

class MenuComponent extends StatefulWidget{
  final List<NavItem> navItems;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onReTap;
  final double spacing;
  const MenuComponent({
    required this.navItems,
    required this.selectedIndex,
    required this.onTap,
    required this.onReTap,
    this.spacing = 5,
    super.key
  });

  @override
  State<StatefulWidget> createState() => _MenuComponentState();
}

class _MenuComponentState extends State<MenuComponent> with WidgetsBindingObserver {
  MainAxisAlignment? _lastAlignment;
  MainAxisSize? _lastStretch;
  final ScrollController _scrollController = ScrollController();
  final TextScaler textScaler = TextScaler.linear(1.0);
  double itemWidth = 50;
  late List<NavItem> items;
  late ColorScheme colors;
  int _selectedIndex = 0;
  final GlobalKey _rowKey = GlobalKey();
  int? _lastItemsLength;
  int? _draggingIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
    items = List.from(widget.navItems);
  }
  
  @override
  void didUpdateWidget(covariant MenuComponent oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isItemsChanged = oldWidget.navItems.length != widget.navItems.length ||
      !oldWidget.navItems.asMap().entries.every(
        (e) => e.value.title == widget.navItems[e.key].title,
      );

    if (isItemsChanged) {
      setState(() {
        items = List.from(widget.navItems);

        if (_selectedIndex >= items.length) {
          _selectedIndex = 0;
        }
      });
    }

    if (oldWidget.selectedIndex != widget.selectedIndex) {
      setState(() {
        _selectedIndex = widget.selectedIndex;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelected();
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final menuBorderRadius = getRadiusByScreen(15);
    final buttonBorderRadius = getAdjustedRadius(menuBorderRadius, - 4);
    colors =  Theme.of(context).colorScheme;
    return ValueListenableBuilder<AlignmentGeometry>(
      valueListenable: SessionInfo.instance.appSettings.bottomNavAligmentNotifier,
      builder: (context, screenAlignment, child) {
        return AnimatedAlign(
          heightFactor: 1.0,
          alignment: screenAlignment,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: child!,
        );
      },
      child: Container(
        margin: EdgeInsets.all(8.0),
        child: GlassContainer(
          borderRadius: menuBorderRadius,
          child: LayoutBuilder(
            builder: (context, constraints) {
              itemWidth = getSize(50, constraints.maxWidth, space: widget.spacing);
              return AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                child: Listener(
                  onPointerSignal: (pointerSignal) {
                    if (pointerSignal is PointerScrollEvent && _scrollController.hasClients) {
                      final delta = pointerSignal.scrollDelta.dy != 0
                          ? pointerSignal.scrollDelta.dy
                          : pointerSignal.scrollDelta.dx;

                      final targetOffset = (_scrollController.offset + delta).clamp(
                        _scrollController.position.minScrollExtent,
                        _scrollController.position.maxScrollExtent,
                      );

                      _scrollController.jumpTo(targetOffset);
                    }
                  },
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        buildTrashBox(
                          false,
                          buttonBorderRadius
                        ),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: ListenableBuilder(
                              listenable: Listenable.merge([
                                SessionInfo.instance.appSettings.bottomNavStretchNotifier,
                                SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier,
                              ]),
                              builder: (context, child) {
                                final stretch = SessionInfo.instance.appSettings.bottomNavStretchNotifier.value;
                                final aligment = SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value;
                                final availableWidth = (constraints.maxWidth - 8.0).clamp(0.0, double.infinity);
                                final contentWidth = items.length * itemWidth + (items.length - 1) * widget.spacing;

                                final targetWidth = stretch == MainAxisSize.max
                                    ? (availableWidth > contentWidth ? availableWidth : contentWidth)
                                    : contentWidth;
                                final itemsLengthChanged = _lastItemsLength != null && _lastItemsLength != items.length;
                                _lastItemsLength = items.length;

                                final isLayoutChanged =
                                    (_lastAlignment != null && _lastAlignment != aligment) ||
                                    (_lastStretch != null && _lastStretch != stretch);

                                _lastAlignment = aligment;
                                _lastStretch = stretch;
                                return SizedBox (
                                  width: targetWidth,
                                  child: Stack(
                                    children: [
                                      AnimatedPositioned(
                                        duration: (isLayoutChanged || itemsLengthChanged) ? Duration.zero : const Duration(milliseconds: 400),
                                        curve: Curves.easeOutCubic,
                                        left: _calculatePillLeft(availableWidth),
                                        top: 0,
                                        bottom: 0,
                                        width: itemWidth,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: colors.primary,
                                            borderRadius: buttonBorderRadius,
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x20000000),
                                                blurRadius: 8,
                                                offset: Offset(0, 2),
                                                blurStyle: BlurStyle.outer,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      DragTarget<int>(
                                        onWillAcceptWithDetails: (details) {
                                          return details.data != 0;
                                        },
                                        onAcceptWithDetails: (details) async {
                                          final int oldIndex = details.data;
                                          final renderBox = _rowKey.currentContext?.findRenderObject() as RenderBox?;
                                          if (renderBox == null) return;

                                          final localPosition = renderBox.globalToLocal(details.offset);
                                          final slotWidth = itemWidth + widget.spacing;

                                          final totalContentWidth = items.length * itemWidth + (items.length - 1) * widget.spacing;

                                          double startOffset = 0.0;
                                          if (renderBox.size.width > totalContentWidth) {
                                            if (aligment == MainAxisAlignment.center) {
                                              startOffset = (renderBox.size.width - totalContentWidth) / 2;
                                            } else if (aligment == MainAxisAlignment.end) {
                                              startOffset = renderBox.size.width - totalContentWidth;
                                            }
                                          }

                                          final centerDx = localPosition.dx + (itemWidth / 2) - startOffset;
                                          final rawIndex = (centerDx / slotWidth).floor();

                                          final maxIndex = items.length - 3;
                                          final int newIndex = rawIndex.clamp(1, maxIndex);

                                          if (oldIndex != newIndex) {
                                            setState(() {
                                              final item = items.removeAt(oldIndex);
                                              items.insert(newIndex, item);

                                              if (_selectedIndex == oldIndex) {
                                                _selectedIndex = newIndex;
                                              } else if (oldIndex < _selectedIndex && newIndex >= _selectedIndex) {
                                                _selectedIndex--;
                                              } else if (oldIndex > _selectedIndex && newIndex <= _selectedIndex) {
                                                _selectedIndex++;
                                              }
                                            });
                                            debugPrint('$oldIndex $newIndex');
                                            SessionInfo.instance.moveNavItem(oldIndex - 1, newIndex - 1);
                                            await StorageService.instance.saveAppSettings(SessionInfo.instance.appSettings);
                                            
                                          }
                                        },
                                        builder: (context, candidateData, rejectedData) {
                                          return Row(
                                            key: _rowKey,
                                            mainAxisAlignment: aligment,
                                            mainAxisSize: stretch,
                                            spacing: widget.spacing,
                                            children: List.generate(
                                              items.length,
                                              (index) {
                                                final item = items[index];
                                                final isSelected = _selectedIndex == index;
                                                final text = item.obj?.name ?? item.title;
                                                final isCustom = item.obj != null;


                                                Widget buttonContent = getButtonContext(
                                                  isSelected,
                                                  text,
                                                  item,
                                                  buttonBorderRadius,
                                                  index: index
                                                );


                                                if (isCustom) {
                                                  final itemCard = getButtonContext(
                                                    true,
                                                    text,
                                                    item,
                                                    buttonBorderRadius,
                                                    index: index
                                                  );
                                                  return LongPressDraggable<int>(
                                                    data: index,
                                                    feedback: Card(
                                                      shape: RoundedRectangleBorder(borderRadius: buttonBorderRadius),
                                                      color: colors.primary,
                                                      child: Opacity(
                                                        opacity: 0.8,
                                                        child: SizedBox(
                                                          width: itemWidth,
                                                          child: itemCard
                                                        ),
                                                      ),
                                                    ),
                                                    childWhenDragging: itemCard,
                                                    onDragStarted: () {
                                                      setState(() {
                                                        _draggingIndex = index;
                                                      });
                                                    },
                                                    onDragEnd: (details) {
                                                      setState(() {
                                                        _draggingIndex = null;
                                                      });
                                                    },
                                                    onDragCompleted: () {
                                                      setState(() {
                                                        _draggingIndex = null;
                                                      });
                                                    },
                                                    child: MouseRegion(
                                                      cursor: SystemMouseCursors.click,
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          if(_selectedIndex == index){
                                                            widget.onReTap(index);
                                                            return;
                                                          }

                                                          setState(() {
                                                            _selectedIndex = index;
                                                          });
                                                          _scrollToSelected();
                                                          widget.onTap(index);
                                                        },
                                                        onSecondaryTapDown: (details) => _showContextMenu(context, details.globalPosition, index),
                                                        child: buttonContent,
                                                      ),
                                                    ),
                                                  );
                                                }

                                                return MouseRegion(
                                                  cursor: SystemMouseCursors.click,
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      if(_selectedIndex == index){
                                                        widget.onReTap(index);
                                                        return;
                                                      }

                                                      setState(() {
                                                        _selectedIndex = index;
                                                      });
                                                      _scrollToSelected();
                                                      widget.onTap(index);
                                                    },
                                                    child: buttonContent,
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        }
                                      )
                                    ],
                                  )
                                );
                              }
                            )
                          ),
                        ),
                      ],
                    )
                  )
                )
              );
            }
          )
        )
      ),
    );
  }

  Widget getButtonContext(bool isSelected, String? text, NavItem item, BorderRadius buttonBorderRadius, { int index = -1 }){
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      height: textScaler.scale(48),
      alignment: Alignment.center,
      width: itemWidth,
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      decoration: BoxDecoration(
        border: Border.all(
          width: 0,
          color: Colors.transparent,
        ),
        color: (item.obj == null || _draggingIndex == null) ? Colors.transparent : _draggingIndex == index ? colors.surfaceContainerHighest : colors.primaryContainer,
        borderRadius: buttonBorderRadius,
      ),
      child: Opacity(
        opacity: _draggingIndex == index ? 0.5 : 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isSelected ? item.activeIcon : item.baseIcon,
              color: isSelected && _draggingIndex == null
                  ? colors.onPrimary
                  : colors.onSurface,
              size: textScaler.scale(isSelected ? 25 : 22),
              shadows: [
                if(isSelected && _draggingIndex == null)
                  Shadow(
                    offset: Offset(0, 1.5),
                    blurRadius: 1.5,
                    color: const Color(0xDC126CC0),
                  ),
              ],
              semanticLabel: item.tooltip
            ),
            if(text != null)
              Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                textScaler: textScaler,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  height: 1.0,
                  color: isSelected && _draggingIndex == null
                    ? colors.onPrimary
                    : colors.onSurface,
                  fontSize: isSelected ? 11 : 10,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),  
          ],
        ),
      )
    );
  }

  Widget buildTrashBox(bool isTrashOnLeft, BorderRadius buttonBorderRadius) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      child: _draggingIndex != null
          ? DragTarget<int>(
          onWillAcceptWithDetails: (details) => true,
          onAcceptWithDetails: (details) async {
            final index = details.data;
            final removedItem = items[index]; 

            setState(() {
              items.removeAt(index);
              if (_selectedIndex == index) {
                _selectedIndex = 0;
                widget.onTap(0);
              } else if (_selectedIndex > index) {
                _selectedIndex--;
              }
              _draggingIndex = null;
            });

            SessionInfo.instance.removeNavItem(removedItem);
          },
          builder: (context, candidateData, rejectedData) {
            final isHovering = candidateData.isNotEmpty;
            final divider = Divider(
              color: colors.onPrimary,
              thickness: 1,
              height: 1.5,
            );
            final double minSize = 42;
            final trash = Padding(
              padding: const EdgeInsets.only(right: 4, top: 4),
              child: SizedBox(
                height: textScaler.scale(42),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    constraints: BoxConstraints(
                      minWidth: minSize,
                      minHeight: minSize,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isHovering ? Colors.redAccent : const Color(0xCCFF0000),
                      borderRadius: buttonBorderRadius,
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: textScaler.scale(22),
                      color: colors.onPrimary,
                      semanticLabel: 'Удалить вкладку',
                    ),
                  ),
                ),
              ),
            );
            return Column(
                spacing: 5,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [trash, divider],
              );
          },
        )
      : const SizedBox.shrink(),
    );
  }

  double _calculatePillLeft(double containerWidth) {
    final contentWidth = items.length * itemWidth + (items.length - 1) * widget.spacing;
    final stretch = SessionInfo.instance.appSettings.bottomNavStretchNotifier.value;
    final freeSpace = (stretch == MainAxisSize.max && containerWidth > contentWidth)
        ? containerWidth - contentWidth
        : 0.0;

    final alignment = SessionInfo.instance.appSettings.bottomNavContentAligmentNotifier.value;
    final baseOffset = switch (alignment) {
      MainAxisAlignment.center => freeSpace / 2,
      MainAxisAlignment.end => freeSpace,
      _ => 0.0,
    };

    return baseOffset + _selectedIndex * (itemWidth + widget.spacing);
  }

  ModelType getType(ScheduleObject obj) => obj is Group ? ModelType.group : obj is Teacher ? ModelType.teacher : ModelType.auditory;

  Future<void> _showContextMenu(BuildContext context, Offset globalPosition, int index) async {
    final item = items[index];
    if (item.obj == null) return;

    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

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
                      item.obj!.name ?? 'Действия',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                  Divider(height: 1, color: colors.onPrimary),
                  _buildGlassContextItem(
                    popupContext,
                    'delete',
                    'Открепить',
                    icon: Icons.delete_outline_rounded,
                    textColor: Colors.redAccent,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (result == 'delete' && mounted) {
      setState(() {
        items.removeAt(index);
        if (_selectedIndex == index) {
          _selectedIndex = 0;
          widget.onTap(0);
        } else if (_selectedIndex > index) {
          _selectedIndex--;
        }
      });
      await SessionInfo.instance.appSettings.removeNavItem(item);
    }
  }

  Widget _buildGlassContextItem(
    BuildContext popupContext,
    String value,
    String title, {
    IconData? icon,
    Color? textColor,
    bool isLast = false,
  }) {
    textColor ??= colors.onPrimary;
    final radius = BorderRadius.vertical(
      bottom: isLast ? const Radius.circular(15) : Radius.zero,
    );

    return InkWell(
        onTap: () => Navigator.pop(popupContext, value),
        borderRadius: radius,
        splashColor: colors.primary.withAlpha(216),
        highlightColor: colors.secondary.withAlpha(216),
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
                  Icons.delete_rounded,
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
    super.dispose();
    _scrollController.dispose();
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients || itemWidth <= 0) return;

    final viewportWidth = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final targetOffset = (_selectedIndex * (itemWidth + widget.spacing) + 4.0 + (itemWidth / 2)) - (viewportWidth / 2);
    final clampedOffset = targetOffset.clamp(0.0, maxScroll);

    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
}