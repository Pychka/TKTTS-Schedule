import 'dart:ui';
import 'package:tktts_schedule/l10n/app_localizations.dart';

AppLocalizations getBackgroundL10n(String? savedLanguageCode) {
  final systemLang = PlatformDispatcher.instance.locale.languageCode;
  final targetLang = savedLanguageCode ?? systemLang;
  
  final safeLocale = ['ru', 'en'].contains(targetLang) 
      ? Locale(targetLang) 
      : const Locale('ru');
      
  return lookupAppLocalizations(safeLocale);
}