// lib/models/chat_message_model.dart
// Represents one message in the AI chatbot

class ChatMessage {
  final String text;
  final bool isUser;     // true = user sent it, false = AI replied
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.time,
  });
}
