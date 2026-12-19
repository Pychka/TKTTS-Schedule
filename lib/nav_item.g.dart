// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nav_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NavItemAdapter extends TypeAdapter<NavItem> {
  @override
  final typeId = 8;

  @override
  NavItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        default:
          reader.read();
      }
    }
    return NavItem(
      baseIcon: field0 as IconData,
      activeIcon: field1 as IconData,
      obj: field2 as RoadMap?,
    );
  }

  @override
  void write(BinaryWriter writer, NavItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.baseIcon)
      ..writeByte(1)
      ..write(obj.activeIcon)
      ..writeByte(2)
      ..write(obj.obj);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NavItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
