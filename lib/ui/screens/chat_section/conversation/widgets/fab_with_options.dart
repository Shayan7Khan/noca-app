import 'package:flutter/material.dart';
import 'package:noca/ui/screens/chat_section/conversation/conversation_view_model.dart';

class FabWithOptionsWidget extends StatelessWidget {
  final ConversationViewModel viewModel;

  const FabWithOptionsWidget({Key? key, required this.viewModel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => viewModel.createNewConversation(),
      backgroundColor: Colors.blue,
      child: Icon(Icons.chat, color: Colors.white),
    );
  }
}
