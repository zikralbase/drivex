import 'package:drivex/core/widgets/staggered_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/core/widgets/skeletons.dart';
import 'package:drivex/features/favorites/providers/favorites_providers.dart';
import 'package:drivex/features/vehicles/presentation/widgets/vehicle_card.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteVehiclesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favoritesAsync.when(
        loading: () => const VehicleGridSkeleton(itemCount: 2),
        error: (e, _) =>
            Center(child: Text('Could not load favorites 😕\n$e')),
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return const EmptyState(
              emoji: '❤️',
              title: 'No favorites yet',
              message: 'Tap the heart on any vehicle to save it here.',
            );
          }

          final width = MediaQuery.of(context).size.width;
          final crossAxisCount = width >= 1100
              ? 4
              : width >= 700
                  ? 3
                  : 2;

          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: vehicles.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.78,
            ),
                        itemBuilder: (context, index) => StaggeredItem(
              index: index,
              child: VehicleCard(vehicle: vehicles[index]),
            ),
          );
        },
      ),
    );
  }
}