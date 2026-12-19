// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'road_map.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoadMapAdapter extends TypeAdapter<RoadMap> {
  @override
  final typeId = 4;

  @override
  RoadMap read(BinaryReader reader) {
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
    return RoadMap(
      id: (field0 as num).toInt(),
      type: field1 as ModelType,
      showType: field3 == null ? ShowType.today : field3 as ShowType,
      previous: field2 as RoadMap?,
      selectedDate: field4 as DateTime?,
      name: field5 as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RoadMap obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.previous)
      ..writeByte(3)
      ..write(obj.showType)
      ..writeByte(4)
      ..write(obj.selectedDate)
      ..writeByte(5)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadMapAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
