// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_request_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FriendRequestAdapter extends TypeAdapter<FriendRequest> {
  @override
  final int typeId = 24;

  @override
  FriendRequest read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendRequest(
      id: fields[0] as int?,
      fkSourceId: fields[1] as int?,
      fkTargetId: fields[2] as int?,
      status: fields[3] as String?,
      note: fields[4] as String?,
      createdAt: fields[5] as dynamic,
      updatedAt: fields[6] as int?,
      timeAgo: fields[7] as dynamic,
      source: fields[8] as User?,
    )..listOfMutualFriends = (fields[9] as List?)?.cast<MutualFriendModel>();
  }

  @override
  void write(BinaryWriter writer, FriendRequest obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkSourceId)
      ..writeByte(2)
      ..write(obj.fkTargetId)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.note)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.timeAgo)
      ..writeByte(8)
      ..write(obj.source)
      ..writeByte(9)
      ..write(obj.listOfMutualFriends);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendRequestAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
