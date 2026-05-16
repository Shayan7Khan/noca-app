// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_friends_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NearbyFriendAdapter extends TypeAdapter<NearbyFriend> {
  @override
  final int typeId = 27;

  @override
  NearbyFriend read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NearbyFriend(
      (fields[16] as List).cast<UserWorkObject>(),
      id: fields[0] as int?,
      firstName: fields[1] as String?,
      lastName: fields[2] as String?,
      imageUrl: fields[3] as String?,
      isOnline: fields[5] as bool?,
      updatedAt: fields[6] as String?,
      isFriend: fields[7] as String?,
      isBestFriend: fields[8] as String?,
      nearbyLocation: fields[11] as Location?,
      timeAgo: fields[13] as dynamic,
      distance: fields[9] as double?,
      unit: fields[10] as String?,
      usersInfo: fields[12] as UsersInfo?,
      interests: (fields[14] as List?)?.cast<Interests>(),
      listOfMutualFriends: (fields[15] as List?)?.cast<ListOfMutualFriends>(),
    )..imageBytes = fields[4] as Uint8List?;
  }

  @override
  void write(BinaryWriter writer, NearbyFriend obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.imageBytes)
      ..writeByte(5)
      ..write(obj.isOnline)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.isFriend)
      ..writeByte(8)
      ..write(obj.isBestFriend)
      ..writeByte(9)
      ..write(obj.distance)
      ..writeByte(10)
      ..write(obj.unit)
      ..writeByte(11)
      ..write(obj.nearbyLocation)
      ..writeByte(12)
      ..write(obj.usersInfo)
      ..writeByte(13)
      ..write(obj.timeAgo)
      ..writeByte(14)
      ..write(obj.interests)
      ..writeByte(15)
      ..write(obj.listOfMutualFriends)
      ..writeByte(16)
      ..write(obj.works);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NearbyFriendAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
