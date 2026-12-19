import 'dart:async';
import 'package:hive_ce/hive.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/alignment_mini.dart';
import 'package:tktts_schedule/app_theme_type.dart';
import 'package:tktts_schedule/nav_item.dart';
import 'package:tktts_schedule/storage_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tktts_schedule/themes/light_blue.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 6)
class AppSettings {
  @HiveField(0, defaultValue: 2)
  int bottomNavContentAligment = 2;
  @HiveField(1)
  AlignmentMini? bottomNavAligment = AlignmentMini(x: 0, y: 1.0);
  @HiveField(2, defaultValue: 1)
  int bottomNavStretch = 1;
  @HiveField(3)
  List<NavItem>? navItems;
  @HiveField(4)
  AppThemeType? appThemeType;
  @HiveField(5)
  String? localy;

  late final ValueNotifier<AppThemeType> appThemeTypeNotifier = ValueNotifier<AppThemeType>(appThemeType ?? AppThemeType.blueLight);
  late final ValueNotifier<MainAxisAlignment> bottomNavContentAligmentNotifier = ValueNotifier(bottomNavContentAligmentValue);
  late final ValueNotifier<Alignment> bottomNavAligmentNotifier = ValueNotifier(bottomNavAligmentValue);
  late final ValueNotifier<MainAxisSize> bottomNavStretchNotifier = ValueNotifier(bottomNavStretchValue);
  late final ValueNotifier<Locale?> localyNotifier = ValueNotifier<Locale?>(localy != null ? Locale(localy!) : null);

  MainAxisAlignment get bottomNavContentAligmentValue => MainAxisAlignment.values[bottomNavContentAligment];

  ThemeData getTheme(Brightness brightness){
    AppThemeType themeType = switch (appThemeType) {
      AppThemeType.system => brightness == Brightness.dark ? AppThemeType.blueDark : AppThemeType.blueLight,
      null => AppThemeType.blueLight,
      _ => appThemeType!
    };
    final themes = AppThemes().themes;
    return themes[themeType] ?? themes.values.first;
  }

  Future<void> setAppTheme(AppThemeType appThemeType) async {
    this.appThemeType = appThemeType;
    appThemeTypeNotifier.value = appThemeType;
    await StorageService.instance.saveAppSettings(this);
  }

  Future<void> setlocaly(String? localy) async {
    this.localy = localy;
    localyNotifier.value = localy != null ? Locale(localy) : null;
    await initializeDateFormatting(localy, null);
    Intl.defaultLocale = localy;
    await StorageService.instance.saveAppSettings(this);
  }

  Future<void> addNavItem(NavItem item) async {
    navItems ??= [];
    navItems!.add(item);
    await StorageService.instance.saveAppSettings(this);
  }

  Future<void> removeNavItem(NavItem item) async {
    navItems ??= [];
    if(navItems!.remove(item)){
      await StorageService.instance.saveAppSettings(this);
    }
  }

  set bottomNavContentAligmentValue(MainAxisAlignment value){
    bottomNavContentAligment = value.index;
    bottomNavContentAligmentNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }

  Alignment get bottomNavAligmentValue => bottomNavAligment == null ? Alignment(0, 1.0) : Alignment(bottomNavAligment!.x, bottomNavAligment!.y);

  set bottomNavAligmentValue(Alignment value){
    bottomNavAligment = AlignmentMini(x: value.x, y: value.y);
    bottomNavAligmentNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }

  MainAxisSize get bottomNavStretchValue => MainAxisSize.values[bottomNavStretch];

  set bottomNavStretchValue(MainAxisSize value){
    bottomNavStretch = value.index;
    bottomNavStretchNotifier.value = value;
    unawaited(StorageService.instance.saveAppSettings(this));
  }
}