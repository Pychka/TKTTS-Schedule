import 'package:hive_ce_flutter/adapters.dart';

part 'app_theme_type.g.dart';
@HiveType(typeId: 10)
enum AppThemeType {
  @HiveField(0)
  light,
  @HiveField(1)
  dark,
  @HiveField(2)
  blueLight,
  @HiveField(3)
  blueDark,
  @HiveField(4)
  system
}