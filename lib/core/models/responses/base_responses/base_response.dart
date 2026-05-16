class BaseResponse {
  bool success = false;
  String? error = "error";

  BaseResponse(this.success, this.error);

  BaseResponse.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'] ?? "error";
  }

  toJson() {
    return {
      'success': success,
      'error': error,
    };
  }
}
