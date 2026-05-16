// ignore_for_file: unnecessary_brace_in_string_interps

class AcceptFriendRequestBody {
  String? status;
  String? phoneNumber;
  int? fkTargetId;
  String? phone;
  String? code;

  AcceptFriendRequestBody(
      {this.status, this.phoneNumber, this.fkTargetId, this.phone, this.code});

  AcceptFriendRequestBody.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    phoneNumber = json['phone_number'];
    fkTargetId = json['fk_target_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['phone_number'] = "${code}${phone}";
    data['fk_target_id'] = fkTargetId;
    return data;
  }
}
