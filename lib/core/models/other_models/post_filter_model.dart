class PostFilter {
  Friends? friends;
  PostType? postType;
  Location? location;
  Suggestions? suggestions;

  PostFilter({this.friends, this.postType, this.location, this.suggestions});

  PostFilter.fromJson(Map<String, dynamic> json) {
    friends = json['friends'];
    postType = json['post_type'];
    location = json['location'];
    suggestions = json['suggestions'];
  }
  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['friends'] = friends;
    data['post_type'] = postType;
    data['location'] = location;
    data['suggestions'] = suggestions;
    return data;
  }
}

class Friends {
  bool? friends;
  bool? friendsOfFriends;
  bool? bestFriends;
  bool? allOfThose;

  Friends(
      {this.friends, this.friendsOfFriends, this.bestFriends, this.allOfThose});

  Friends.fromJson(Map<String, dynamic> json) {
    friends = json['friends'];
    friendsOfFriends = json['friends_of_friends'];
    bestFriends = json['best_friends'];
    allOfThose = json['all_of_those'];
  }
  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['friends'] = friends;
    data['friends_of_friends'] = friendsOfFriends;
    data['best_friends'] = bestFriends;
    data['all_of_those'] = allOfThose;
    return data;
  }
}

class PostType {
  bool? invite;
  bool? dinner;

  PostType({this.invite, this.dinner});
  PostType.fromJson(Map<String, dynamic> json) {
    invite = json['invite'];
    dinner = json['dinner'];
  }
  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['invite'] = invite;
    data['dinner'] = dinner;
    return data;
  }
}

class Location {
  double? latitude;
  double? longitude;
  int? sourceId;

  Location({this.latitude, this.longitude, this.sourceId});

  Location.fromJson(Map<String, dynamic> json) {
    latitude = double.parse(json['latitude'].toString());
    longitude = double.parse(json['longitude'].toString());
    sourceId = json['sourceId'];
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['sourceId'] = sourceId;
    return data;
  }
}

class Suggestions {}
