// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_theme_type.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppThemeTypeAdapter extends TypeAdapter<AppThemeType> {
  @override
  final typeId = 10;

  @override
  AppThemeType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AppThemeType.light;
      case 1:
        return AppThemeType.dark;
      case 2:
        return AppThemeType.blueLight;
      case 3:
        return AppThemeType.blueDark;
      case 4:
        return AppThemeType.system;
      default:
        return AppThemeType.light;
    }
  }

  @override
  void write(BinaryWriter writer, AppThemeType obj) {
    switch (obj) {
      case AppThemeType.light:
        writer.writeByte(0);
      case AppThemeType.dark:
        writer.writeByte(1);
      case AppThemeType.blueLight:
        writer.writeByte(2);
      case AppThemeType.blueDark:
        writer.writeByte(3);
      case AppThemeType.system:
        writer.writeByte(4);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppThemeTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
