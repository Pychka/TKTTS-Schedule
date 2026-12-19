// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 6;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2, field3, field4, field5;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        default:
          reader.read();
      }
    }
    return AppSettings()
      ..bottomNavContentAligment = field0 == null ? 2 : (field0 as num).toInt()
      ..bottomNavAligment = field1 as AlignmentMini?
      ..bottomNavStretch = field2 == null ? 1 : (field2 as num).toInt()
      ..navItems = (field3 as List?)?.cast<NavItem>()
      ..appThemeType = field4 as AppThemeType?
      ..localy = field5 as String?;
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.bottomNavContentAligment)
      ..writeByte(1)
      ..write(obj.bottomNavAligment)
      ..writeByte(2)
      ..write(obj.bottomNavStretch)
      ..writeByte(3)
      ..write(obj.navItems)
      ..writeByte(4)
      ..write(obj.appThemeType)
      ..writeByte(5)
      ..write(obj.localy);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
