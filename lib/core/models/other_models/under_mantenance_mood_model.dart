class UnderMaintenance {
  bool? isUnderMaintenance;
  String? underMaintenanceMessage;
  UnderMaintenance({this.isUnderMaintenance, this.underMaintenanceMessage});

  UnderMaintenance.fromJson(json) {
    isUnderMaintenance = json['is_under_maintenance'];
    underMaintenanceMessage = json['under_maintenance_message'];
  }

  Map<String, dynamic> json() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['is_under_maintenance'] = isUnderMaintenance;
    data['under_maintenance_message'] = underMaintenanceMessage;
    return data;
  }
}
