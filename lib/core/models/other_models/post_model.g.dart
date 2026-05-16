// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PostModelAdapter extends TypeAdapter<PostModel> {
  @override
  final int typeId = 0;

  @override
  PostModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostModel(
      id: fields[0] as int?,
      description: fields[1] as String?,
      fkUserId: fields[2] as int?,
      fkPostTypeId: fields[3] as int?,
      fkPostLocationId: fields[4] as int?,
      fkPostVisibilityOptionId: fields[5] as int?,
      expireAt: fields[7] as String?,
      createdAt: fields[8] as String?,
      updatedAt: fields[9] as int?,
      user: fields[10] as TargetUser,
      postLocation: fields[11] as PostLocations?,
      postType: fields[12] as PostType?,
      timeAgo: fields[14] as dynamic,
      postVisibilityOption: fields[13] as PostVisibilityOption?,
      postResponse: fields[16] as int,
      fkConversationId: fields[6] as int?,
      isArchived: fields[17] as bool?,
      alreadyJoined: fields[18] as bool?,
      image: fields[19] as String?,
      eventTitle: fields[20] as String?,
      isShowMore: fields[21] as bool,
      isInterested: fields[22] as bool?,
      eventInterestList: (fields[23] as List).cast<PostResponses>(),
      interestedUsers: (fields[24] as List).cast<TargetUser>(),
      isReached: fields[25] as bool,
    )..postResponseList = (fields[15] as List?)?.cast<PostResponses>();
  }

  @override
  void write(BinaryWriter writer, PostModel obj) {
    writer
      ..writeByte(26)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.fkUserId)
      ..writeByte(3)
      ..write(obj.fkPostTypeId)
      ..writeByte(4)
      ..write(obj.fkPostLocationId)
      ..writeByte(5)
      ..write(obj.fkPostVisibilityOptionId)
      ..writeByte(6)
      ..write(obj.fkConversationId)
      ..writeByte(7)
      ..write(obj.expireAt)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.user)
      ..writeByte(11)
      ..write(obj.postLocation)
      ..writeByte(12)
      ..write(obj.postType)
      ..writeByte(13)
      ..write(obj.postVisibilityOption)
      ..writeByte(14)
      ..write(obj.timeAgo)
      ..writeByte(15)
      ..write(obj.postResponseList)
      ..writeByte(16)
      ..write(obj.postResponse)
      ..writeByte(17)
      ..write(obj.isArchived)
      ..writeByte(18)
      ..write(obj.alreadyJoined)
      ..writeByte(19)
      ..write(obj.image)
      ..writeByte(20)
      ..write(obj.eventTitle)
      ..writeByte(21)
      ..write(obj.isShowMore)
      ..writeByte(22)
      ..write(obj.isInterested)
      ..writeByte(23)
      ..write(obj.eventInterestList)
      ..writeByte(24)
      ..write(obj.interestedUsers)
      ..writeByte(25)
      ..write(obj.isReached);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TargetUserAdapter extends TypeAdapter<TargetUser> {
  @override
  final int typeId = 1;

  @override
  TargetUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TargetUser(
      id: fields[0] as int?,
      firstName: fields[1] as String?,
      lastName: fields[2] as String?,
      userName: fields[3] as String?,
      imageUrl: fields[5] as String?,
      email: fields[4] as String?,
      mobile: fields[6] as String?,
      isPhoneVerified: fields[7] as bool?,
      userInfoAdded: fields[8] as bool?,
      userInterestAdded: fields[9] as bool?,
      gender: fields[12] as String?,
      createdAt: fields[13] as int?,
      updatedAt: fields[14] as dynamic,
      isFriend: fields[15] as bool?,
      isBestFriend: fields[16] as bool?,
      isFriendOfFriend: fields[17] as bool?,
      isOnline: fields[10] as bool?,
      isSocialAuth: fields[11] as bool?,
      businessProfile: fields[18] as BusinessProfile?,
      requestSent: fields[19] as bool?,
      requestReceived: fields[20] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, TargetUser obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.userName)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.mobile)
      ..writeByte(7)
      ..write(obj.isPhoneVerified)
      ..writeByte(8)
      ..write(obj.userInfoAdded)
      ..writeByte(9)
      ..write(obj.userInterestAdded)
      ..writeByte(10)
      ..write(obj.isOnline)
      ..writeByte(11)
      ..write(obj.isSocialAuth)
      ..writeByte(12)
      ..write(obj.gender)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt)
      ..writeByte(15)
      ..write(obj.isFriend)
      ..writeByte(16)
      ..write(obj.isBestFriend)
      ..writeByte(17)
      ..write(obj.isFriendOfFriend)
      ..writeByte(18)
      ..write(obj.businessProfile)
      ..writeByte(19)
      ..write(obj.requestSent)
      ..writeByte(20)
      ..write(obj.requestReceived);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TargetUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PostLocationsAdapter extends TypeAdapter<PostLocations> {
  @override
  final int typeId = 2;

  @override
  PostLocations read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostLocations(
      id: fields[0] as int?,
      name: fields[1] as String?,
      googleMapId: fields[2] as int?,
      createdAt: fields[3] as int?,
      updatedAt: fields[4] as int?,
    )
      ..latitude = fields[5] as double?
      ..longitude = fields[6] as double?;
  }

  @override
  void write(BinaryWriter writer, PostLocations obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.googleMapId)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt)
      ..writeByte(5)
      ..write(obj.latitude)
      ..writeByte(6)
      ..write(obj.longitude);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostLocationsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PostTypeAdapter extends TypeAdapter<PostType> {
  @override
  final int typeId = 3;

  @override
  PostType read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostType(
      id: fields[0] as int?,
      name: fields[1] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PostType obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PostVisibilityOptionAdapter extends TypeAdapter<PostVisibilityOption> {
  @override
  final int typeId = 4;

  @override
  PostVisibilityOption read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostVisibilityOption(
      id: fields[0] as int?,
      name: fields[1] as String?,
      icon: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PostVisibilityOption obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.icon);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostVisibilityOptionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PostResponsesAdapter extends TypeAdapter<PostResponses> {
  @override
  final int typeId = 5;

  @override
  PostResponses read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PostResponses(
      id: fields[0] as int?,
      fkUserId: fields[1] as int?,
      fkPostId: fields[2] as int?,
      user: fields[5] as dynamic,
    )
      ..createdAt = fields[3] as dynamic
      ..updatedAt = fields[4] as dynamic;
  }

  @override
  void write(BinaryWriter writer, PostResponses obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkUserId)
      ..writeByte(2)
      ..write(obj.fkPostId)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt)
      ..writeByte(5)
      ..write(obj.user);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PostResponsesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BusinessProfileAdapter extends TypeAdapter<BusinessProfile> {
  @override
  final int typeId = 25;

  @override
  BusinessProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BusinessProfile(
      id: fields[0] as int?,
      businessName: fields[1] as String?,
      tagline: fields[2] as String?,
      description: fields[3] as String?,
      country: fields[4] as String?,
      stateProvince: fields[5] as String?,
      address: fields[6] as String?,
      profileCompleted: fields[7] as bool?,
      status: fields[8] as String?,
      fkUserId: fields[9] as int?,
      createdAt: fields[10] as String?,
      updatedAt: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BusinessProfile obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.businessName)
      ..writeByte(2)
      ..write(obj.tagline)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.country)
      ..writeByte(5)
      ..write(obj.stateProvince)
      ..writeByte(6)
      ..write(obj.address)
      ..writeByte(7)
      ..write(obj.profileCompleted)
      ..writeByte(8)
      ..write(obj.status)
      ..writeByte(9)
      ..write(obj.fkUserId)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusinessProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EventInterestsAdapter extends TypeAdapter<EventInterests> {
  @override
  final int typeId = 26;

  @override
  EventInterests read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventInterests(
      id: fields[0] as int?,
      fkPostId: fields[1] as int?,
      createdAt: fields[2] as String?,
      updatedAt: fields[3] as String?,
      deletedAt: fields[4] as String?,
      user: fields[5] as User?,
    );
  }

  @override
  void write(BinaryWriter writer, EventInterests obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fkPostId)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.updatedAt)
      ..writeByte(4)
      ..write(obj.deletedAt)
      ..writeByte(5)
      ..write(obj.user);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventInterestsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
