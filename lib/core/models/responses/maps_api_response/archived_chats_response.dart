import 'package:noca/core/models/other_models/conversation_model.dart';
import 'package:noca/core/models/responses/base_responses/base_response.dart';

class ArchivedChatResponse extends BaseResponse {
  Body? body;

  ArchivedChatResponse(success, error) : super(success, error);

  ArchivedChatResponse.fromJson(Map<String, dynamic> json)
      : super.fromJson(json) {
    success = json['success'] ?? false;
    error = json['error'];
    body = json['body'] != null ? Body.fromJson(json['body']) : null;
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

class Body {
  List<ConversationModel>? archivedConversations;
  int? totalArchivedConversations;

  Body({this.archivedConversations, this.totalArchivedConversations});

  Body.fromJson(Map<String, dynamic> json) {
    if (json['conversations'] != null) {
      archivedConversations = <ConversationModel>[];
      json['conversations'].forEach((v) {
        archivedConversations!.add(ConversationModel.fromJson(v));
      });
    }
    totalArchivedConversations = json['totalArchivedConversations'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (archivedConversations != null) {
      data['conversations'] =
          archivedConversations!.map((v) => v.toJson()).toList();
    }
    data['totalArchivedConversations'] = totalArchivedConversations;
    return data;
  }
}
