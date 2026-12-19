import 'package:material_ui/material_ui.dart';
import 'package:tktts_schedule/l10n/app_localizations.dart';

extension ThemeContextExt on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}