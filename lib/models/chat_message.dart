enum MessageRole {
  user,
  assistant,
}

class ChatMessage {
  final String id;
  final String text;
  final MessageRole role;
  final DateTime timestamp;
  final bool isProcessing;

  ChatMessage({
    required this.id,
    required this.text,
    required this.role,
    required this.timestamp,
    this.isProcessing = false,
  });

  bool get isUser => role == MessageRole.user;

  // Helper method to create a user message
  static ChatMessage user({required String text}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      role: MessageRole.user,
      timestamp: DateTime.now(),
    );
  }

  // Helper method to create an assistant message
  static ChatMessage assistant(
      {required String text, bool isProcessing = false}) {
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      role: MessageRole.assistant,
      timestamp: DateTime.now(),
      isProcessing: isProcessing,
    );
  }
}
