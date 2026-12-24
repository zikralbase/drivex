import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/widgets/empty_state.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        emoji: '📅',
        title: 'Bookings',
        message: 'Your reservations will appear here.',
      ),
    );
  }
}