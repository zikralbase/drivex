import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/app_loader.dart';
import 'package:drivex/features/vehicles/providers/vehicle_providers.dart';

class VehicleDetailsPage extends ConsumerWidget {
  const VehicleDetailsPage({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicleAsync = ref.watch(vehicleByIdProvider(vehicleId));

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: vehicleAsync.when(
        loading: () => const AppLoader(message: 'Loading vehicle...'),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (vehicle) {
          if (vehicle == null) {
            return const Center(child: Text('Vehicle not found'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(vehicle.displayName,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.md),
              Text(vehicle.description ?? 'No description'),
            ],
          );
        },
      ),
    );
  }
}