class PostBody {
  String? description;
  int? postTypeId;
  int? fkPostVisibilityOptionId;
  PostLocation? postLocation;
  String? expiryAt;

  PostBody({
    this.description,
    this.postTypeId,
    this.fkPostVisibilityOptionId,
    this.postLocation,
    this.expiryAt,
  });

  PostBody.fromJson(Map<String, dynamic> json) {
    description = json['description'];
    postTypeId = json['fk_post_type_id'];
    fkPostVisibilityOptionId = json['fk_post_visibility_option_id'];
    postLocation = json['post_location'] != null
        ? PostLocation.fromJson(json['post_location'])
        : null;
    expiryAt = json['expireAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['description'] = description;
    data['fk_post_type_id'] = postTypeId;
    data['fk_post_visibility_option_id'] = fkPostVisibilityOptionId;
    if (postLocation != null) {
      data['post_location'] = postLocation?.toJson();
    }
    data['expireAt'] = expiryAt;
    return data;
  }
}

class PostLocation {
  String? name;
  int? googleMapId;
  double? latitude;
  double? longitude;

  PostLocation({this.name, this.googleMapId});

  PostLocation.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    googleMapId = json['google_map_id'];
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['google_map_id'] = googleMapId;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }

  PostLocation.dummyData() {
    PostLocation(name: "dummy", googleMapId: 1);
  }
}
