class MessageResponse {
  final int? id;
  final String type;
  final String message;
  String status;

  MessageResponse({
    this.id,
    required this.message,
    required this.type,
    required this.status,
  });
}
