import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/widgets/empty_state.dart';

class VehiclesPage extends StatelessWidget {
  const VehiclesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        emoji: '🚗',
        title: 'Vehicles',
        message: 'Browse, search, and filter all available vehicles.',
      ),
    );
  }
}