import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @actions.
  ///
  /// In ru, this message translates to:
  /// **'Действия'**
  String get actions;

  /// No description provided for @added.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено'**
  String get added;

  /// No description provided for @addToFavorite.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в избранное'**
  String get addToFavorite;

  /// No description provided for @all.
  ///
  /// In ru, this message translates to:
  /// **'Полностью'**
  String get all;

  /// No description provided for @autoUpdate.
  ///
  /// In ru, this message translates to:
  /// **'Автообновление'**
  String get autoUpdate;

  /// No description provided for @center.
  ///
  /// In ru, this message translates to:
  /// **'По центру'**
  String get center;

  /// No description provided for @changelog.
  ///
  /// In ru, this message translates to:
  /// **'Список изменений'**
  String get changelog;

  /// No description provided for @cleanSearch.
  ///
  /// In ru, this message translates to:
  /// **'Очистить поиск'**
  String get cleanSearch;

  /// No description provided for @clearAppSettings.
  ///
  /// In ru, this message translates to:
  /// **'Очистить настройки приложения'**
  String get clearAppSettings;

  /// No description provided for @clearSearchHistory.
  ///
  /// In ru, this message translates to:
  /// **'Очистить историю поиска'**
  String get clearSearchHistory;

  /// No description provided for @clearUserSettings.
  ///
  /// In ru, this message translates to:
  /// **'Очистить пользовательские настройки'**
  String get clearUserSettings;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @collapseSearchResult.
  ///
  /// In ru, this message translates to:
  /// **'Свернуть результаты поиска'**
  String get collapseSearchResult;

  /// No description provided for @confirmClearAppSettings.
  ///
  /// In ru, this message translates to:
  /// **'Вы точно хотите безвозвратно удалить настройки приложения?'**
  String get confirmClearAppSettings;

  /// No description provided for @confirmClearSearchHistory.
  ///
  /// In ru, this message translates to:
  /// **'Вы точно хотите безвозвратно удалить историю поиска?'**
  String get confirmClearSearchHistory;

  /// No description provided for @confirmClearUserSettings.
  ///
  /// In ru, this message translates to:
  /// **'Вы точно хотите безвозвратно удалить пользовательские настройки?'**
  String get confirmClearUserSettings;

  /// No description provided for @currentVersion.
  ///
  /// In ru, this message translates to:
  /// **'Текущая версия: {version}'**
  String currentVersion(String version);

  /// No description provided for @saveSearchHistory.
  ///
  /// In ru, this message translates to:
  /// **'Сохранять историю поиска'**
  String get saveSearchHistory;

  /// No description provided for @ux.
  ///
  /// In ru, this message translates to:
  /// **'Удобство использования'**
  String get ux;

  /// No description provided for @dark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get dark;

  /// No description provided for @darkBlue.
  ///
  /// In ru, this message translates to:
  /// **'Тёмно-синяя'**
  String get darkBlue;

  /// No description provided for @design.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get design;

  /// No description provided for @file.
  ///
  /// In ru, this message translates to:
  /// **'Файл'**
  String get file;

  /// No description provided for @fromToday.
  ///
  /// In ru, this message translates to:
  /// **'С текущего дня'**
  String get fromToday;

  /// No description provided for @hour.
  ///
  /// In ru, this message translates to:
  /// **'ч.'**
  String get hour;

  /// No description provided for @image.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get image;

  /// No description provided for @import.
  ///
  /// In ru, this message translates to:
  /// **'Импорт'**
  String get import;

  /// No description provided for @itemsLocation.
  ///
  /// In ru, this message translates to:
  /// **'Расположение элементов'**
  String get itemsLocation;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @lastUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Обновлено: {date}'**
  String lastUpdated(String date);

  /// No description provided for @importedSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Импортировано ({name})'**
  String importedSchedule(String name);

  /// No description provided for @later.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get later;

  /// No description provided for @left.
  ///
  /// In ru, this message translates to:
  /// **'Слева'**
  String get left;

  /// No description provided for @lessonNumber.
  ///
  /// In ru, this message translates to:
  /// **'{number} пара'**
  String lessonNumber(int number);

  /// No description provided for @light.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get light;

  /// No description provided for @lightBlue.
  ///
  /// In ru, this message translates to:
  /// **'Светло-синяя'**
  String get lightBlue;

  /// No description provided for @loadingError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка загрузки: {error}'**
  String loadingError(String error);

  /// No description provided for @location.
  ///
  /// In ru, this message translates to:
  /// **'Расположение'**
  String get location;

  /// No description provided for @minute.
  ///
  /// In ru, this message translates to:
  /// **'мин.'**
  String get minute;

  /// No description provided for @newVersion.
  ///
  /// In ru, this message translates to:
  /// **'Новая версия: {version}'**
  String newVersion(String version);

  /// No description provided for @no.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get no;

  /// No description provided for @noData.
  ///
  /// In ru, this message translates to:
  /// **'Нет данных'**
  String get noData;

  /// No description provided for @noLessonsApi.
  ///
  /// In ru, this message translates to:
  /// **'Пар нет😭'**
  String get noLessonsApi;

  /// No description provided for @noLessonsDb.
  ///
  /// In ru, this message translates to:
  /// **'Локально пар нет.\nПопробуйте подключиться к интернету'**
  String get noLessonsDb;

  /// No description provided for @noLessonsMock.
  ///
  /// In ru, this message translates to:
  /// **'Пары не найдены.'**
  String get noLessonsMock;

  /// No description provided for @notFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get notFound;

  /// No description provided for @pin.
  ///
  /// In ru, this message translates to:
  /// **'Закрепить'**
  String get pin;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileTitle;

  /// No description provided for @releaseDate.
  ///
  /// In ru, this message translates to:
  /// **'Дата релиза: {date}'**
  String releaseDate(String date);

  /// No description provided for @removed.
  ///
  /// In ru, this message translates to:
  /// **'Удалено'**
  String get removed;

  /// No description provided for @right.
  ///
  /// In ru, this message translates to:
  /// **'Справа'**
  String get right;

  /// No description provided for @saved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get saved;

  /// No description provided for @saveSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить расписание'**
  String get saveSchedule;

  /// No description provided for @scheduleChangesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изменения в расписании {name}'**
  String scheduleChangesTitle(String name);

  /// No description provided for @scheduleCopied.
  ///
  /// In ru, this message translates to:
  /// **'Расписание скопировано'**
  String get scheduleCopied;

  /// No description provided for @scheduleImport.
  ///
  /// In ru, this message translates to:
  /// **'Импорт расписания'**
  String get scheduleImport;

  /// No description provided for @scheduleLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить расписание. Проверьте интернет.'**
  String get scheduleLoadFailed;

  /// No description provided for @scheduleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Расписание'**
  String get scheduleTitle;

  /// No description provided for @searchHolder.
  ///
  /// In ru, this message translates to:
  /// **'Выберите из списка'**
  String get searchHolder;

  /// No description provided for @selectObject.
  ///
  /// In ru, this message translates to:
  /// **'Выберите объект'**
  String get selectObject;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @share.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get share;

  /// No description provided for @shareSchedule.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться расписанием'**
  String get shareSchedule;

  /// No description provided for @showType.
  ///
  /// In ru, this message translates to:
  /// **'Тип отображения'**
  String get showType;

  /// No description provided for @singleDay.
  ///
  /// In ru, this message translates to:
  /// **'Отдельные дни'**
  String get singleDay;

  /// No description provided for @size.
  ///
  /// In ru, this message translates to:
  /// **'Размер'**
  String get size;

  /// No description provided for @stretchByContent.
  ///
  /// In ru, this message translates to:
  /// **'Растянуть под контент'**
  String get stretchByContent;

  /// No description provided for @stretchByScreen.
  ///
  /// In ru, this message translates to:
  /// **'Растянуть по экрану'**
  String get stretchByScreen;

  /// No description provided for @subgroup.
  ///
  /// In ru, this message translates to:
  /// **'Подгруппа {number}'**
  String subgroup(int number);

  /// No description provided for @subgroups.
  ///
  /// In ru, this message translates to:
  /// **'Подгруппы'**
  String get subgroups;

  /// No description provided for @system.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get system;

  /// No description provided for @taskBar.
  ///
  /// In ru, this message translates to:
  /// **'Панель задач'**
  String get taskBar;

  /// No description provided for @text.
  ///
  /// In ru, this message translates to:
  /// **'Текст'**
  String get text;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Текущий день'**
  String get today;

  /// No description provided for @unpin.
  ///
  /// In ru, this message translates to:
  /// **'Открепить'**
  String get unpin;

  /// No description provided for @update.
  ///
  /// In ru, this message translates to:
  /// **'Обновление'**
  String get update;

  /// No description provided for @updateAction.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get updateAction;

  /// No description provided for @updateAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Доступно обновление'**
  String get updateAvailable;

  /// No description provided for @version.
  ///
  /// In ru, this message translates to:
  /// **'Версия: {version}'**
  String version(String version);

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @scheduleUpdateGroup.
  ///
  /// In ru, this message translates to:
  /// **'Обновление в расписании у группы {name}'**
  String scheduleUpdateGroup(Object name);

  /// No description provided for @scheduleUpdateAuditory.
  ///
  /// In ru, this message translates to:
  /// **'Обновление в расписании в аудитории {name}'**
  String scheduleUpdateAuditory(Object name);

  /// No description provided for @scheduleUpdateTeacher.
  ///
  /// In ru, this message translates to:
  /// **'Обновление в расписании у преподавателя {name}'**
  String scheduleUpdateTeacher(Object name);

  /// No description provided for @yes.
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get yes;

  /// No description provided for @scheduleUpdatesChannelName.
  ///
  /// In ru, this message translates to:
  /// **'Изменения в расписании'**
  String get scheduleUpdatesChannelName;

  /// No description provided for @scheduleUpdatesChannelDesc.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления об изменении пар в избранном расписании'**
  String get scheduleUpdatesChannelDesc;

  /// No description provided for @subgroupShort.
  ///
  /// In ru, this message translates to:
  /// **'{number} п/г'**
  String subgroupShort(int number);

  /// No description provided for @teacherShort.
  ///
  /// In ru, this message translates to:
  /// **'преп.: {name}'**
  String teacherShort(String name);

  /// No description provided for @groupShort.
  ///
  /// In ru, this message translates to:
  /// **'гр.: {name}'**
  String groupShort(String name);

  /// No description provided for @auditoryShort.
  ///
  /// In ru, this message translates to:
  /// **'ауд.: {name}'**
  String auditoryShort(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
