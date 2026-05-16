class Report {
  int? id;
  int? fkUserId;
  int? fkReportedUserId;
  int? updatedAt;
  int? createdAt;

  Report(
      {this.id,
      this.fkUserId,
      this.fkReportedUserId,
      this.updatedAt,
      this.createdAt});

  Report.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fkUserId = json['fk_user_id'];
    fkReportedUserId = json['fk_reported_user_id'];
    updatedAt = json['updatedAt'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fk_user_id'] = fkUserId;
    data['fk_reported_user_id'] = fkReportedUserId;
    data['updatedAt'] = updatedAt;
    data['createdAt'] = createdAt;
    return data;
  }
}
