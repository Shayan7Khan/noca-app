class RejectBody {
  int? fkTargetId;
  String? status;

  RejectBody({this.fkTargetId, this.status});

  RejectBody.fromJson(Map<String, dynamic> json) {
    fkTargetId = json['fk_target_id'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fk_target_id'] = fkTargetId;
    data['status'] = status;
    return data;
  }
}
