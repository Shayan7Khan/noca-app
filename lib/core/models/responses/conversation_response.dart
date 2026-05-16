import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ConversationResponse extends BaseResponse {
  List<ConversationModel>? conversation;

  ConversationResponse(super.success, super.error, this.conversation);

  ConversationResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    conversation = <ConversationModel>[];
    if (json['body'] != null) {
      json['body'].forEach((v) {
        conversation?.add(ConversationModel.fromJson(v));
      });
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (conversation != null) {
      data['body'] = conversation!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
