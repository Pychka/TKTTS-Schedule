// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_info.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserInfoAdapter extends TypeAdapter<UserInfo> {
  @override
  final typeId = 1;

  @override
  UserInfo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0,
        field2,
        field3,
        field4,
        field5,
        field6,
        field7,
        field8,
        field9,
        field10;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 2:
          field2 = reader.read();
        case 3:
          field3 = reader.read();
        case 4:
          field4 = reader.read();
        case 5:
          field5 = reader.read();
        case 6:
          field6 = reader.read();
        case 7:
          field7 = reader.read();
        case 8:
          field8 = reader.read();
        case 9:
          field9 = reader.read();
        case 10:
          field10 = reader.read();
        default:
          reader.read();
      }
    }
    return UserInfo()
      ..coupleId = (field0 as num).toInt()
      ..showType = field2 as ShowType
      ..favoriteGroups = (field3 as Set).cast<int>()
      ..favoriteTeachers = (field4 as Set).cast<int>()
      ..favoriteAuditories = (field5 as Set).cast<int>()
      ..trackedObject = field6 as TrackedObject?
      ..saveRoadMap = field7 == null ? true : field7 as bool
      ..roadMap = field8 as RoadMap?
      ..lastSync = field9 as DateTime?
      ..syncIntervalMinutes = field10 == null ? 60 : (field10 as num).toInt();
  }

  @override
  void write(BinaryWriter writer, UserInfo obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.coupleId)
      ..writeByte(2)
      ..write(obj.showType)
      ..writeByte(3)
      ..write(obj.favoriteGroups)
      ..writeByte(4)
      ..write(obj.favoriteTeachers)
      ..writeByte(5)
      ..write(obj.favoriteAuditories)
      ..writeByte(6)
      ..write(obj.trackedObject)
      ..writeByte(7)
      ..write(obj.saveRoadMap)
      ..writeByte(8)
      ..write(obj.roadMap)
      ..writeByte(9)
      ..write(obj.lastSync)
      ..writeByte(10)
      ..write(obj.syncIntervalMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserInfoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
