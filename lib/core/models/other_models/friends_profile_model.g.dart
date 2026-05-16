// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_profile_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FriendsProfileModelAdapter extends TypeAdapter<FriendsProfileModel> {
  @override
  final int typeId = 10;

  @override
  FriendsProfileModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsProfileModel(
      isMyFriend: fields[0] as bool,
      isBestFriend: fields[1] as bool,
      userData: fields[3] as FriendsUserDataModel,
      listOfMutualFriends: (fields[4] as List).cast<MutualFriendModel>(),
      location: fields[5] as FriendsLocationModel?,
      friend: fields[2] as FriendsModel?,
    );
  }

  @override
  void write(BinaryWriter writer, FriendsProfileModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.isMyFriend)
      ..writeByte(1)
      ..write(obj.isBestFriend)
      ..writeByte(2)
      ..write(obj.friend)
      ..writeByte(3)
      ..write(obj.userData)
      ..writeByte(4)
      ..write(obj.listOfMutualFriends)
      ..writeByte(5)
      ..write(obj.location);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsProfileModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendModelAdapter extends TypeAdapter<FriendModel> {
  @override
  final int typeId = 11;

  @override
  FriendModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendModel(
      id: fields[0] as int?,
      fkSourceId: fields[1] as int?,
      fkTargetId: fields[2] as int?,
      isBestFriend: fields[3] as bool?,
      createdAt: fields[4] as int?,
      updatedAt: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, FriendModel obj) {
    writer
      ..writeByte(6)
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
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendsUserDataModelAdapter extends TypeAdapter<FriendsUserDataModel> {
  @override
  final int typeId = 12;

  @override
  FriendsUserDataModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsUserDataModel(
      id: fields[0] as int?,
      firstName: fields[1] as String?,
      lastName: fields[2] as String?,
      email: fields[3] as String?,
      imageUrl: fields[4] as String?,
      userName: fields[5] as String?,
      mobile: fields[6] as String?,
      dateOfBirth: fields[13] as String?,
      livesIn: fields[7] as UserPlace?,
      hometowns: (fields[9] as List?)?.cast<UserPlace>(),
      schools: (fields[10] as List?)?.cast<UserSchoolObject>(),
      works: (fields[8] as List).cast<UserWorkObject>(),
      interests: (fields[11] as List).cast<InterestModel>(),
      posts: (fields[12] as List).cast<PostModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, FriendsUserDataModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.imageUrl)
      ..writeByte(5)
      ..write(obj.userName)
      ..writeByte(6)
      ..write(obj.mobile)
      ..writeByte(7)
      ..write(obj.livesIn)
      ..writeByte(8)
      ..write(obj.works)
      ..writeByte(9)
      ..write(obj.hometowns)
      ..writeByte(10)
      ..write(obj.schools)
      ..writeByte(11)
      ..write(obj.interests)
      ..writeByte(12)
      ..write(obj.posts)
      ..writeByte(13)
      ..write(obj.dateOfBirth);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsUserDataModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendsTargetModelAdapter extends TypeAdapter<FriendsTargetModel> {
  @override
  final int typeId = 13;

  @override
  FriendsTargetModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsTargetModel(
      id: fields[0] as int?,
      firstName: fields[1] as String,
      lastName: fields[2] as String,
      imageUrl: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, FriendsTargetModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.imageUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsTargetModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendsLocationModelAdapter extends TypeAdapter<FriendsLocationModel> {
  @override
  final int typeId = 14;

  @override
  FriendsLocationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendsLocationModel(
      id: fields[0] as int?,
      name: fields[1] as String?,
      latitude: fields[2] as double?,
      longitude: fields[3] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, FriendsLocationModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendsLocationModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
