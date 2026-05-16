import 'package:noca/core/models/responses/base_responses/base_response.dart';

class UploadFileResponse extends BaseResponse {
  FileRes? body;

  UploadFileResponse(success, error) : super(success, error);

  UploadFileResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    body = json['body'] != null ? FileRes.fromJson(json['body']) : null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (body != null) {
      data['body'] = body!.toJson();
    }
    return data;
  }
}

class FileRes {
  // String? message;
  String? url;

  FileRes(
      {
      // this.message,
      this.url});

  FileRes.fromJson(Map<String, dynamic> json) {
    // message = json['message'];
    url = json['url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    // data['message'] = message;
    data['url'] = url;
    return data;
  }
}
