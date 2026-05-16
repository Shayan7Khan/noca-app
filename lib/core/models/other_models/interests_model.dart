class Interest {
  int? id;
  String? title;
  String? imageUrl;
  int? createdAt;
  int? updatedAt;
  UserInterest? userInterest;

  Interest(
      {this.id,
      this.title,
      this.imageUrl,
      this.createdAt,
      this.updatedAt,
      this.userInterest});

  Interest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    imageUrl = json['image_url'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    userInterest = json['users_interest'] != null
        ? UserInterest.fromJson(json['users_interest'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['image_url'] = imageUrl;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    if (userInterest != null) {
      data['users_interest'] = userInterest!.toJson();
    }
    return data;
  }
}

class UserInterest {
  int? id;
  int? fkUserId;
  int? fkInterestId;
  int? createdAt;
  int? updatedAt;

  UserInterest(
      {this.id,
      this.fkUserId,
      this.fkInterestId,
      this.createdAt,
      this.updatedAt});

  UserInterest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkInterestId = json['fk_interest_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_interest_id'] = fkInterestId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
