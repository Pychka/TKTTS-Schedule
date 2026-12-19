import 'package:material_ui/material_ui.dart';

class SettingsGroup {
  final String Function(BuildContext context) titleBuilder;
  final IconData icon;
  final Widget? targetScreen;
  final List<Widget> widgets;

  const SettingsGroup({
    required this.titleBuilder,
    required this.icon,
    required this.widgets,
    this.targetScreen,
  });
}