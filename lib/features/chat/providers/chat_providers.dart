import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/chat/data/chat_message.dart';
import 'package:drivex/features/chat/data/chat_service.dart';

class ChatState {
  const ChatState({
    required this.messages,
    required this.isSending,
  });

  final List<ChatMessage> messages;
  final bool isSending;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  @override
  ChatState build() {
    return ChatState(
      messages: [
        ChatMessage(
          role: 'assistant',
          text:
              "Hi! I'm DriveX AI 🤖🚗 Ask me things like 'cheap SUV for 5 people' or 'automatic hybrid under \$80'.",
          createdAt: DateTime.now(),
        ),
      ],
      isSending: false,
    );
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final userMsg = ChatMessage(
      role: 'user',
      text: trimmed,
      createdAt: DateTime.now(),
    );

    final updated = [...state.messages, userMsg];
    state = state.copyWith(messages: updated, isSending: true);

    try {
      final history = state.messages
          .where((m) => !m.isUser)
          .take(6)
          .map((m) => m.toHistoryJson())
          .toList()
          .reversed
          .toList();

      final reply = await ChatService.sendMessage(
        message: trimmed,
        history: history,
      );

      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: 'assistant',
            text: reply,
            createdAt: DateTime.now(),
          ),
        ],
        isSending: false,
      );
    } catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: 'assistant',
            text: 'Oops, I had trouble connecting 😕 (${e.toString()})',
            createdAt: DateTime.now(),
          ),
        ],
        isSending: false,
      );
    }
  }

  void clear() {
    state = ChatState(
      messages: [
        ChatMessage(
          role: 'assistant',
          text: 'Chat cleared ✨ Ask me anything about our cars!',
          createdAt: DateTime.now(),
        ),
      ],
      isSending: false,
    );
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, ChatState>(ChatNotifier.new);