import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tktts_schedule/models/data_base.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/screens/additional/menu_component.dart';
import 'package:tktts_schedule/screens/additional/settings/design_settings_screen.dart';
import 'package:tktts_schedule/screens/additional/settings/task_bar_settings_sceen.dart';
import 'package:tktts_schedule/screens/additional/settings/updates_screen.dart';
import 'package:tktts_schedule/screens/additional/settings/ux_settings_screen.dart';
import 'package:tktts_schedule/screens/import_schedule_screen.dart';
import 'package:tktts_schedule/screens/profile_screen.dart';
import 'package:tktts_schedule/screens/schedule_screen.dart';
import 'package:tktts_schedule/screens/settings_screen.dart';
import 'package:tktts_schedule/services/auto_update_app/release.dart';
import 'package:tktts_schedule/services/auto_update_app/update_service.dart';
import 'package:tktts_schedule/services/notifications/android_notification_service.dart';
import 'package:tktts_schedule/session_info.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:tktts_schedule/theme_context_ext.dart';
import 'package:tktts_schedule/ui_models/changed_lesson.dart';
import 'package:tktts_schedule/ui_models/model_type.dart';
import 'package:tktts_schedule/ui_models/road_map.dart';
import 'package:tktts_schedule/ui_models/settings_group.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart' as legacy;

class MainScreen extends StatefulWidget{
  const MainScreen({super.key});

  @override
  State<StatefulWidget> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final ScrollController _scheduleScrollController = ScrollController();
  int _currentIndex = 0;
  int _selectedNavIndex = 0;
  late final List<Widget> _screens;
  List<NavItem> currentNavItems = [];

  @override
  void initState() {
    super.initState();
    SessionInfo.instance.scheduleService.currentModelNotifier.addListener(_syncNavIndexWithCurrentModel);
    _screens = [
      ScheduleScreen(
        scrollController: _scheduleScrollController,
      ),
      const ProfileScreen(),
      Center(child: SettingsScreen(
        groups: [
          SettingsGroup(
            titleBuilder: (context) => context.l10n.taskBar,
            icon: Icons.display_settings_rounded,
            widgets: [
              TaskBarSettingsScreen()
            ]
          ),
          SettingsGroup(
            titleBuilder: (context) => context.l10n.design,
            icon: Icons.brush,
            widgets: [
              DesignSettingsScreen()
            ]
          ),
          SettingsGroup(
            titleBuilder: (context) => context.l10n.import,
            icon: Icons.import_export_outlined,
            widgets: [
              ImportScheduleScreen()
            ]
          ),
          SettingsGroup(
            titleBuilder: (context) => context.l10n.update,
            icon: Icons.download_rounded,
            widgets: [
              UpdatesScreen()
            ]
          ),
          SettingsGroup(
            titleBuilder: (context) => context.l10n.ux,
            icon: Icons.app_registration,
            widgets: [
              UXSettingsScreen()
            ]
          ),
        ]
      )),
    ];
    AndroidNotificationService.onNotificationTap = _handleNotificationPayload;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialPayload = await AndroidNotificationService.getInitialPayload();
      if (initialPayload != null) {
        _handleNotificationPayload(initialPayload);
      }
      if (mounted) {
        await _checkForUpdates();
      }
    });
  }

  Future<void> _handleNotificationPayload(String payload) async {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final id = data['id'] as int;
      final typeName = data['type'] as String;
      final name = data['name'] as String;
      final dateStr = data['date'] as String?;
      final removed = (data['removed'] as List<dynamic>? ?? [])
        .map((e) => ChangedLesson.fromJson(e as Map<String, dynamic>))
        .toList();
      final added = (data['added'] as List<dynamic>? ?? [])
        .map((e) => ChangedLesson.fromJson(e as Map<String, dynamic>))
        .toList();

      final type = ModelType.values.firstWhere((e) => e.name == typeName);
      final date = dateStr != null ? DateTime.parse(dateStr) : null;

      if (mounted) {
        if(_currentIndex != 0){
          setState(() {
            _currentIndex = 0;
          });
        }
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: Text('Изменения в расписании $name'),
            content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [                    
                  ..._buildGroupedSection(context, '${context.l10n.removed}:', removed),
                  if (removed.isNotEmpty && added.isNotEmpty)
                    const Divider(height: 20, color: Colors.blueGrey,),
                  ..._buildGroupedSection(context, '${context.l10n.added}:', added),
                ],
              ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  context.l10n.close
                ),
              ),
            ],
          ),
        );
      }

      await SessionInfo.instance.scheduleService.changeModel(
        RoadMap(
          id: id,
          type: type,
          showType: SessionInfo.instance.userInfo.showType,
          selectedDate: date,
        ),
      );
    } catch (e) {
      debugPrint('Ошибка обработки payload уведомления: $e');
    }
  }

  List<Widget> _buildGroupedSection(
    BuildContext context,
    String title,
    List<ChangedLesson> lessons,
  ) {
    if (lessons.isEmpty) return [];

    final sorted = [...lessons]..sort((a, b) {
        final dateCmp = DateUtils.dateOnly(a.date).compareTo(DateUtils.dateOnly(b.date));
        return dateCmp != 0 ? dateCmp : a.start.compareTo(b.start);
      });

    final grouped = groupBy(sorted, (lesson) => DateUtils.dateOnly(lesson.date));

    return [
      Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      const SizedBox(height: 8),
      ...grouped.entries.map((entry) {
        final date = entry.key;
        final dayLessons = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  DateFormat('dd.MM (EEEE)').format(date),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              ...dayLessons.map(
                (lesson) => Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 8),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${lesson.start}–${lesson.end} ',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        TextSpan(
                          text: '${lesson.name}\n',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                        if (lesson.additionalData.isNotEmpty)
                          TextSpan(
                            text: lesson.additionalData,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                              height: 1.3,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;
    return PopScope(
      canPop: false, 
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        if(_currentIndex == 0 && await SessionInfo.instance.userInfo.back()){
          await SessionInfo.instance.scheduleService.changeModel(SessionInfo.instance.userInfo.roadMap);
        }
        else if(context.mounted){
          final bool shouldLeave = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Вы хотите выйти?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Остаться'),
                ),
                TextButton(
                  onPressed: () {
                    if (Platform.isAndroid) {
                      SystemNavigator.pop();
                    } else if (!Platform.isIOS) {
                      exit(0);
                    }
                  },
                  child: const Text('Выйти'),
                ),
              ],
            ),
          ) ??
          false;

          if (shouldLeave && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(
          child: Scaffold(
            backgroundColor: colorScheme.surface, 
            extendBody: true,
            body: IndexedStack(
              index: _currentIndex.clamp(0, currentNavItems.length),
              children: _screens,
            ),
            bottomNavigationBar: ListenableBuilder(
              listenable: SessionInfo.instance,
              builder:(context, child) {
                final pinnedItems = SessionInfo.instance.appSettings.navItems ?? [];

                final baseItems = _buildNavItems(context);

                currentNavItems = [
                  baseItems[0],
                  ...pinnedItems,
                  baseItems[1],
                  baseItems[2],
                ];
                return MenuComponent(
                  navItems: currentNavItems,
                  selectedIndex: _selectedNavIndex,
                  onTap: (index) {
                    final obj = currentNavItems[index];
                    final screenIndex = baseItems.indexWhere((b) => b.title == obj.title);
                    if(obj.obj == null){
                      setState(() {
                        _currentIndex = screenIndex != -1 ? screenIndex : 0;
                        _selectedNavIndex = index;
                      });
                    }
                    else{
                      SessionInfo.instance.scheduleService.changeModel(obj.obj!, changeSelection: true);
                      setState(() {
                        _currentIndex = 0;
                        _selectedNavIndex = index;
                      });
                    }
                  },
                  onReTap: (index) async {
                    final item = currentNavItems[index];

                    if (index == 0 || item.obj != null) {
                      if (_scrollScheduleToTop()) return;

                      await SessionInfo.instance.scheduleService.updateSchedule();
                    }
                  },
                );
              },
            )
          ),
        )
      )
    );
  }

  List<NavItem> _buildNavItems(BuildContext context) {
    final l10n = context.l10n;
    return [
      NavItem(
        baseIcon: Icons.table_chart_outlined,
        activeIcon: Icons.table_chart_rounded,
        tooltip: l10n.scheduleTitle,
        title: l10n.scheduleTitle,
      ),
      NavItem(
        baseIcon: Icons.person_outline,
        activeIcon: Icons.person,
        tooltip: l10n.profileTitle,
        title: l10n.profileTitle,
      ),
      NavItem(
        baseIcon: Icons.settings,
        activeIcon: Icons.settings,
        tooltip: l10n.settingsTitle,
        title: l10n.settingsTitle,
      ),
    ];
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      await StorageService.instance.saveUserInfo(SessionInfo.instance.userInfo);
    }
  }
  
  void _syncNavIndexWithCurrentModel() {
    if (_currentIndex != 0) return;

    final currentObj = SessionInfo.instance.scheduleService.currentModel?.object.scheduleObject;
    if (currentObj == null) return;

    final targetType = currentObj is Group
        ? ModelType.group
        : currentObj is Teacher
            ? ModelType.teacher
            : ModelType.auditory;

    final index = currentNavItems.indexWhere(
      (item) => item.obj != null && item.obj!.id == currentObj.id && item.obj!.type == targetType,
    );

    final targetIndex = index != -1 ? index : 0;
    if (_selectedNavIndex != targetIndex) {
      setState(() {
        _selectedNavIndex = targetIndex;
      });
    }
  }

  bool _scrollScheduleToTop() {
    if (!_scheduleScrollController.hasClients) return false;
    if (_scheduleScrollController.offset > 20) {
      _scheduleScrollController.animateTo(
        0,
        duration: Duration(milliseconds: max(200, _scheduleScrollController.offset ~/ 4)),
        curve: Curves.easeInOutQuint,
      );
      return true;
    }
    return false;
  }

  
  Future<void> _checkForUpdates() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String version = packageInfo.version;
      final result = await hasUpdate(version);
      if (!result.success) return;

      if (!mounted) return;

      final shouldUpdate = await _showUpdateDialog(version, result.body!);
      if (shouldUpdate != true) return;

      if (!mounted) return;
      await upload(context, result.body!);
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
  }

  Future<bool?> _showUpdateDialog(String currentVersion, Release result) {
    final scaler = TextScaler.linear(1);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        icon: Icon(
          Icons.system_update,
        ),
        title: Text(
          l10n.updateAvailable,
          style: TextStyle(
            fontSize: scaler.scale(18)
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              l10n.currentVersion(currentVersion),
              style: TextStyle(
                fontSize: scaler.scale(16)
              ),
            ),
            Text(
              l10n.newVersion(result.changelog.version),
              style: TextStyle(
                fontSize: scaler.scale(16)
              ),
            ),
            if(result.changelog.date != null)
              Text(
                l10n.releaseDate(DateFormat('dd.MM.yyyy HH:mm').format(result.changelog.date!)),
                style: TextStyle(
                  fontSize: scaler.scale(16)
                ),
              ),
            SizedBox(
              width: double.maxFinite,
              child: ExpansionTile(
                title: Text(
                  l10n.changelog,
                  style: TextStyle(
                    fontSize: scaler.scale(18)
                  ),
                ),
                shape: const Border(),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 12),
                children: [
                  MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(0.9),
                    ),
                    child: MarkdownBody(
                      styleSheet: MarkdownStyleSheet(
                        p: legacy.TextStyle(color: textColor, fontSize: 14),
                        h1: legacy.TextStyle(color: textColor, fontSize: 20, fontWeight: legacy.FontWeight.bold),
                        h2: legacy.TextStyle(color: textColor, fontSize: 18, fontWeight: legacy.FontWeight.bold),
                        h3: legacy.TextStyle(color: textColor, fontSize: 16, fontWeight: legacy.FontWeight.w600),
                        listBullet: legacy.TextStyle(color: theme.colorScheme.primary, fontSize: 14),
                        a: legacy.TextStyle(
                          color: theme.colorScheme.primary,
                          decoration: legacy.TextDecoration.underline,
                        ),
                      ),
                      data: result.changelog.forLocale(SessionInfo.instance.appSettings.localy ?? 'ru'),
                      onTapLink: (String text, String? href, String title) async {
                        if (href != null) {
                          final uri = Uri.tryParse(href);
                          if (uri != null) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              context.l10n.later
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              context.l10n.updateAction
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    SessionInfo.instance.scheduleService.currentModelNotifier.removeListener(_syncNavIndexWithCurrentModel);
    _scheduleScrollController.dispose();
    super.dispose();
  }
}