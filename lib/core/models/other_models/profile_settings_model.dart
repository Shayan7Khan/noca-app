import 'package:noca/core/extensions/bool.extension.core.dart';

class ProfileSettingsModel {
  late ProfileVisibility profileVisibility;
  late MessagePrivacy messagePrivacy;
  ProfileSettingsModel(
      {required this.messagePrivacy, required this.profileVisibility});
}

class ProfileVisibility {
  bool? _friend;
  bool? _public;
  bool? _friendOfFriend;

  bool get friend => _friend.isTrue;
  bool get public => _public.isTrue;
  bool get friendOfFriend => _friendOfFriend.isTrue;

  set friendOfFriend(bool newValue) => _friendOfFriend = newValue;
  set public(bool newValue) => _public = newValue;
  set friend(bool newValue) => _friend = newValue;

  ProfileVisibility.fromJson(Map<String, dynamic> json) {
    _public = json['public'];
    _friendOfFriend = json['friendOfFriend'];
    _friend = json['friend'];
  }

  ProfileVisibility.dummyObject() {
    _public = true;
    _friendOfFriend = true;
    _friend = true;
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['public'] = public;
    data['friendOfFriend'] = friendOfFriend;
    data['friend'] = friend;
    return data;
  }
}

class MessagePrivacy {
  bool? _friend;
  bool? _public;
  bool? _friendOfFriend;

  set friendOfFriend(bool newValue) => _friendOfFriend = newValue;
  set public(bool newValue) => _public = newValue;
  set friend(bool newValue) => _friend = newValue;

  bool get friend => _friend.isTrue;
  bool get public => _public.isTrue;
  bool get friendOfFriend => _friendOfFriend.isTrue;

  MessagePrivacy.fromJson(Map<String, dynamic> json) {
    _public = json['public'];
    _friendOfFriend = json['friendOfFriend'];
    _friend = json['friend'];
  }

  MessagePrivacy.dummyObject() {
    _public = true;
    _friendOfFriend = true;
    _friend = true;
  }
  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['public'] = public;
    data['friendOfFriend'] = friendOfFriend;
    data['friend'] = friend;

    return data;
  }
}

class GeographicPrivacy {
  bool? _friend;
  // bool? _bestFriend;
  bool? _friendOfFriend;

  set friendOfFriend(bool newValue) => _friendOfFriend = newValue;
  // set bestFriend(bool newValue) => _bestFriend = newValue;
  set friend(bool newValue) => _friend = newValue;

  bool get friend => _friend.isTrue;
  // bool get bestFriend => _bestFriend.isTrue;
  bool get friendOfFriend => _friendOfFriend.isTrue;

  GeographicPrivacy.fromJson(Map<String, dynamic> json) {
    // _bestFriend = json['public'];
    _friendOfFriend = json['friendOfFriend'];
    _friend = json['friend'];
  }

  GeographicPrivacy.dummyObject() {
    // _bestFriend = true;
    _friendOfFriend = true;
    _friend = true;
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    // data['public'] = bestFriend;
    data['friendOfFriend'] = friendOfFriend;
    data['friend'] = friend;

    return data;
  }
}

class DistanceUnit {
  String? unit;

  DistanceUnit({this.unit});
  DistanceUnit.fromJson(Map<String, dynamic> json) {
    unit = json['unit'];
  }

  DistanceUnit.dummyObject() {
    unit = 'miles';
  }

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['unit'] = unit;
    return data;
  }
}
