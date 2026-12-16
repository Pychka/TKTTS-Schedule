class ChangelogEntry {
  final String version;
  final DateTime? date;
  final Map<String, String> _markdownByLocale;

  const ChangelogEntry({
    required this.version,
    required this._markdownByLocale,
    this.date,
  });

  factory ChangelogEntry.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'] as Map<String, dynamic>? ?? {};
    return ChangelogEntry(
      version: json['version'] as String? ?? '',
      date: json['date'] != null ? DateTime.tryParse(json['date'] as String) : null,
      markdownByLocale: rawChanges.map(
        (lang, mdText) => MapEntry(lang, mdText as String),
      ),
    );
  }

  String forLocale(String languageCode) {
    return _markdownByLocale[languageCode] ??
        _markdownByLocale['ru'] ??
        (_markdownByLocale.values.isNotEmpty ? _markdownByLocale.values.first : '');
  }
}