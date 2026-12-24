import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/widgets/empty_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        emoji: '👤',
        title: 'Profile',
        message: 'Account info, theme toggle, and logout will appear here.',
      ),
    );
  }
}