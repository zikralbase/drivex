import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/widgets/empty_state.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        emoji: '🤖',
        title: 'AI Chat',
        message: 'Ask me for a cheap SUV for 5 people.',
      ),
    );
  }
}