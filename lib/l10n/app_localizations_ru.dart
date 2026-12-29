// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get actions => 'Действия';

  @override
  String get added => 'Добавлено';

  @override
  String get addToFavorite => 'Добавить в избранное';

  @override
  String get all => 'Полностью';

  @override
  String get autoUpdate => 'Автообновление';

  @override
  String get center => 'По центру';

  @override
  String get changelog => 'Список изменений';

  @override
  String get cleanSearch => 'Очистить поиск';

  @override
  String get clearAppSettings => 'Очистить настройки приложения';

  @override
  String get clearSearchHistory => 'Очистить историю поиска';

  @override
  String get clearUserSettings => 'Очистить пользовательские настройки';

  @override
  String get close => 'Закрыть';

  @override
  String get collapseSearchResult => 'Свернуть результаты поиска';

  @override
  String get confirmClearAppSettings =>
      'Вы точно хотите безвозвратно удалить настройки приложения?';

  @override
  String get confirmClearSearchHistory =>
      'Вы точно хотите безвозвратно удалить историю поиска?';

  @override
  String get confirmClearUserSettings =>
      'Вы точно хотите безвозвратно удалить пользовательские настройки?';

  @override
  String currentVersion(String version) {
    return 'Текущая версия: $version';
  }

  @override
  String get saveSearchHistory => 'Сохранять историю поиска';

  @override
  String get ux => 'Удобство использования';

  @override
  String get dark => 'Тёмная';

  @override
  String get darkBlue => 'Тёмно-синяя';

  @override
  String get design => 'Оформление';

  @override
  String get file => 'Файл';

  @override
  String get fromToday => 'С текущего дня';

  @override
  String get hour => 'ч.';

  @override
  String get image => 'Фото';

  @override
  String get import => 'Импорт';

  @override
  String get itemsLocation => 'Расположение элементов';

  @override
  String get language => 'Язык';

  @override
  String lastUpdated(String date) {
    return 'Обновлено: $date';
  }

  @override
  String importedSchedule(String name) {
    return 'Импортировано ($name)';
  }

  @override
  String get later => 'Позже';

  @override
  String get left => 'Слева';

  @override
  String lessonNumber(int number) {
    return '$number пара';
  }

  @override
  String get light => 'Светлая';

  @override
  String get lightBlue => 'Светло-синяя';

  @override
  String loadingError(String error) {
    return 'Ошибка загрузки: $error';
  }

  @override
  String get location => 'Расположение';

  @override
  String get minute => 'мин.';

  @override
  String newVersion(String version) {
    return 'Новая версия: $version';
  }

  @override
  String get no => 'Нет';

  @override
  String get noData => 'Нет данных';

  @override
  String get noLessonsApi => 'Пар нет😭';

  @override
  String get noLessonsDb =>
      'Локально пар нет.\nПопробуйте подключиться к интернету';

  @override
  String get noLessonsMock => 'Пары не найдены.';

  @override
  String get notFound => 'Ничего не найдено';

  @override
  String get pin => 'Закрепить';

  @override
  String get profileTitle => 'Профиль';

  @override
  String releaseDate(String date) {
    return 'Дата релиза: $date';
  }

  @override
  String get removed => 'Удалено';

  @override
  String get right => 'Справа';

  @override
  String get saved => 'Сохранено';

  @override
  String get saveSchedule => 'Сохранить расписание';

  @override
  String scheduleChangesTitle(String name) {
    return 'Изменения в расписании $name';
  }

  @override
  String get scheduleCopied => 'Расписание скопировано';

  @override
  String get scheduleImport => 'Импорт расписания';

  @override
  String get scheduleLoadFailed =>
      'Не удалось загрузить расписание. Проверьте интернет.';

  @override
  String get scheduleTitle => 'Расписание';

  @override
  String get searchHolder => 'Выберите из списка';

  @override
  String get selectObject => 'Выберите объект';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get share => 'Поделиться';

  @override
  String get shareSchedule => 'Поделиться расписанием';

  @override
  String get showType => 'Тип отображения';

  @override
  String get singleDay => 'Отдельные дни';

  @override
  String get size => 'Размер';

  @override
  String get stretchByContent => 'Растянуть под контент';

  @override
  String get stretchByScreen => 'Растянуть по экрану';

  @override
  String subgroup(int number) {
    return 'Подгруппа $number';
  }

  @override
  String get subgroups => 'Подгруппы';

  @override
  String get system => 'Как в системе';

  @override
  String get taskBar => 'Панель задач';

  @override
  String get text => 'Текст';

  @override
  String get theme => 'Тема';

  @override
  String get today => 'Текущий день';

  @override
  String get unpin => 'Открепить';

  @override
  String get update => 'Обновление';

  @override
  String get updateAction => 'Обновить';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String version(String version) {
    return 'Версия: $version';
  }

  @override
  String get retry => 'Повторить';

  @override
  String scheduleUpdateGroup(Object name) {
    return 'Обновление в расписании у группы $name';
  }

  @override
  String scheduleUpdateAuditory(Object name) {
    return 'Обновление в расписании в аудитории $name';
  }

  @override
  String scheduleUpdateTeacher(Object name) {
    return 'Обновление в расписании у преподавателя $name';
  }

  @override
  String get yes => 'Да';

  @override
  String get scheduleUpdatesChannelName => 'Изменения в расписании';

  @override
  String get scheduleUpdatesChannelDesc =>
      'Уведомления об изменении пар в избранном расписании';

  @override
  String subgroupShort(int number) {
    return '$number п/г';
  }

  @override
  String teacherShort(String name) {
    return 'преп.: $name';
  }

  @override
  String groupShort(String name) {
    return 'гр.: $name';
  }

  @override
  String auditoryShort(String name) {
    return 'ауд.: $name';
  }
}
