class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    required this.createdAt,
  });

  final String role; // 'user' or 'assistant'
  final String text;
  final DateTime createdAt;

  bool get isUser => role == 'user';

  Map<String, String> toHistoryJson() => {'role': role, 'text': text};
}