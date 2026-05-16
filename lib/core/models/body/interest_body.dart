class InterestBody {
  List<int>? interest;

  /// Other fields to be added as well.

  InterestBody({this.interest});

  toJson() {
    Map<String, dynamic> data = <String, dynamic>{};
    data['interestId'] = interest;
    return data;
  }
}
