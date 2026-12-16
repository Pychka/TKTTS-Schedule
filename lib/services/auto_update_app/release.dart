import 'package:tktts_schedule/services/auto_update_app/changelog_entry.dart';

class Release{
  final String downloadUrl;
  final String version;
  final ChangelogEntry changelog;

  Release({
    required this.downloadUrl,
    required this.version,
    required this.changelog
  });
}

class Result<T>{
  final T? body;
  final bool success;

  Result({
    required this.success,
    this.body
  });
}