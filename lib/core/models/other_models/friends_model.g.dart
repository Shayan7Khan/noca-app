// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FriendsModelAdapter extends TypeAdapter<FriendsModel> {
  @override
  final int typeId = 7;

  @override
  FriendsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsModel(
      id: fields[0] as int?,
      fkSourceId: fields[1] as int?,
      fkTargetId: fields[2] as int?,
      isBestFriend: fields[3] as bool?,
      createdAt: fields[4] as int?,
      bestFriendInitiatedBySource: fields[6] as bool?,
      bestFriendInitiatedByTarget: fields[7] as bool?,
      updatedAt: fields[5] as int?,
      friend: fields[8] as FriendsModelUser,
    )..listOfMutualFriends = (fields[9] as List).cast<MutualFriendModel>();
  }

  @override
  void write(BinaryWriter writer, FriendsModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkSourceId)
      ..writeByte(2)
      ..write(obj.fkTargetId)
      ..writeByte(3)
      ..write(obj.isBestFriend)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.bestFriendInitiatedBySource)
      ..writeByte(7)
      ..write(obj.bestFriendInitiatedByTarget)
      ..writeByte(8)
      ..write(obj.friend)
      ..writeByte(9)
      ..write(obj.listOfMutualFriends);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendsModelUserAdapter extends TypeAdapter<FriendsModelUser> {
  @override
  final int typeId = 8;

  @override
  FriendsModelUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsModelUser(
      id: fields[0] as int?,
      firstName: fields[1] as String?,
      lastName: fields[2] as String?,
      imageUrl: fields[3] as String?,
      isBestFriend: fields[4] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, FriendsModelUser obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.isBestFriend);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsModelUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
