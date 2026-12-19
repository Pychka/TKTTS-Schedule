// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracked_object.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TrackedObjectAdapter extends TypeAdapter<TrackedObject> {
  @override
  final typeId = 5;

  @override
  TrackedObject read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        default:
          reader.read();
      }
    }
    return TrackedObject(
      id: (field0 as num).toInt(),
      type: field1 as ModelType,
    );
  }

  @override
  void write(BinaryWriter writer, TrackedObject obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackedObjectAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
