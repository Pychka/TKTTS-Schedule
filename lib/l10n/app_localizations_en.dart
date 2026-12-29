// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actions => 'Actions';

  @override
  String get added => 'Added';

  @override
  String get addToFavorite => 'Add to favorite';

  @override
  String get all => 'All';

  @override
  String get autoUpdate => 'Auto update';

  @override
  String get center => 'Center';

  @override
  String get changelog => 'Changelog';

  @override
  String get cleanSearch => 'Clear search';

  @override
  String get clearAppSettings => 'Reset app settings';

  @override
  String get clearSearchHistory => 'Clear search history';

  @override
  String get clearUserSettings => 'Reset user settings';

  @override
  String get close => 'Close';

  @override
  String get collapseSearchResult => 'Collapse search results';

  @override
  String get confirmClearAppSettings =>
      'Are you sure you want to permanently delete app settings?';

  @override
  String get confirmClearSearchHistory =>
      'Are you sure you want to permanently clear search history?';

  @override
  String get confirmClearUserSettings =>
      'Are you sure you want to permanently delete user settings?';

  @override
  String currentVersion(String version) {
    return 'Current version: $version';
  }

  @override
  String get saveSearchHistory => 'Save search history';

  @override
  String get ux => 'User experience';

  @override
  String get dark => 'Dark';

  @override
  String get darkBlue => 'Dark blue';

  @override
  String get design => 'Design';

  @override
  String get file => 'File';

  @override
  String get fromToday => 'Since today';

  @override
  String get hour => 'h.';

  @override
  String get image => 'Image';

  @override
  String get import => 'Import';

  @override
  String get itemsLocation => 'Item\'s location';

  @override
  String get language => 'Language';

  @override
  String lastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String importedSchedule(String name) {
    return 'Imported ($name)';
  }

  @override
  String get later => 'Later';

  @override
  String get left => 'Left';

  @override
  String lessonNumber(int number) {
    return '$number lesson';
  }

  @override
  String get light => 'Light';

  @override
  String get lightBlue => 'Light blue';

  @override
  String loadingError(String error) {
    return 'Loading error: $error';
  }

  @override
  String get location => 'Location';

  @override
  String get minute => 'min.';

  @override
  String newVersion(String version) {
    return 'New version: $version';
  }

  @override
  String get no => 'No';

  @override
  String get noData => 'No data';

  @override
  String get noLessonsApi => 'No lessons😭';

  @override
  String get noLessonsDb => 'No local lessons.\nTry connecting to the internet';

  @override
  String get noLessonsMock => 'No lessons found.';

  @override
  String get notFound => 'Nothing found';

  @override
  String get pin => 'Pin';

  @override
  String get profileTitle => 'Profile';

  @override
  String releaseDate(String date) {
    return 'Release date: $date';
  }

  @override
  String get removed => 'Removed';

  @override
  String get right => 'Right';

  @override
  String get saved => 'Saved';

  @override
  String get saveSchedule => 'Save schedule';

  @override
  String scheduleChangesTitle(String name) {
    return 'Schedule changes for $name';
  }

  @override
  String get scheduleCopied => 'Schedule copied';

  @override
  String get scheduleImport => 'Import schedule';

  @override
  String get scheduleLoadFailed =>
      'Failed to load schedule. Check your internet connection.';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get searchHolder => 'Select from list';

  @override
  String get selectObject => 'Select Object';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get share => 'Share';

  @override
  String get shareSchedule => 'Share schedule';

  @override
  String get showType => 'Display mode';

  @override
  String get singleDay => 'Single day';

  @override
  String get size => 'Size';

  @override
  String get stretchByContent => 'Stretch by content';

  @override
  String get stretchByScreen => 'Stretch by screen';

  @override
  String subgroup(int number) {
    return 'Subgroup $number';
  }

  @override
  String get subgroups => 'Subgroups';

  @override
  String get system => 'System';

  @override
  String get taskBar => 'TaskBar';

  @override
  String get text => 'Text';

  @override
  String get theme => 'Theme';

  @override
  String get today => 'Today';

  @override
  String get unpin => 'Unpin';

  @override
  String get update => 'Update';

  @override
  String get updateAction => 'Update';

  @override
  String get updateAvailable => 'Update available';

  @override
  String version(String version) {
    return 'Version: $version';
  }

  @override
  String get retry => 'Retry';

  @override
  String scheduleUpdateGroup(Object name) {
    return 'Schedule update for group $name';
  }

  @override
  String scheduleUpdateAuditory(Object name) {
    return 'Schedule update for room $name';
  }

  @override
  String scheduleUpdateTeacher(Object name) {
    return 'Schedule update for teacher $name';
  }

  @override
  String get yes => 'Yes';

  @override
  String get scheduleUpdatesChannelName => 'Schedule changes';

  @override
  String get scheduleUpdatesChannelDesc =>
      'Notifications about lesson changes in favorite schedules';

  @override
  String subgroupShort(int number) {
    return 'subgr. $number';
  }

  @override
  String teacherShort(String name) {
    return 'teacher: $name';
  }

  @override
  String groupShort(String name) {
    return 'gr.: $name';
  }

  @override
  String auditoryShort(String name) {
    return 'room: $name';
  }
}
