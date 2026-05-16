// ignore_for_file: unnecessary_brace_in_string_interps

class AddFriendBody {
  String? fkTargetId;
  String? phoneNumber;
  String? note;
  String? phone;
  String? code;

  AddFriendBody(
      {this.fkTargetId, this.phoneNumber, this.note, this.phone, this.code});

  AddFriendBody.fromJson(Map<String, dynamic> json) {
    fkTargetId = json['fk_target_id'];
    phoneNumber = json['phone_number'];
    note = json['note'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fk_target_id'] = fkTargetId;
    data['phone_number'] = "${code}${phone}";
    data['note'] = note;
    return data;
  }
}
