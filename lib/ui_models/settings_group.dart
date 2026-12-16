import 'package:material_ui/material_ui.dart';

class SettingsGroup {
  final String title;
  final IconData icon;
  final Widget? targetScreen;
  final List<Widget> widgets;

  const SettingsGroup({
    required this.title,
    required this.icon,
    required this.widgets,
    this.targetScreen,
  });
}