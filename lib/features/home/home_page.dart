import 'package:animate_do/animate_do.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/router/app_routes.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/skeletons.dart';
import 'package:drivex/core/widgets/staggered_item.dart';
import 'package:drivex/features/vehicles/presentation/widgets/vehicle_card.dart';
import 'package:drivex/features/vehicles/providers/vehicle_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final featuredAsync = ref.watch(featuredVehiclesProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: Text('Welcome back 👋', style: theme.textTheme.bodyMedium),
            ),
            const SizedBox(height: 4),
            FadeInDown(
              duration: const Duration(milliseconds: 450),
              delay: const Duration(milliseconds: 80),
              child: Text(
                'Find your next ride 🚗',
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Search vehicles...',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => context.go(AppRoutes.vehicles),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 44),
                      ),
                      child: const Text('Browse'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text('Featured vehicles ✨',
                    style: theme.textTheme.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(AppRoutes.vehicles),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            featuredAsync.when(
              loading: () => SizedBox(
                height: 260,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) => const SizedBox(
                    width: 220,
                    child: VehicleCardSkeleton(),
                  ),
                ),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Could not load featured vehicles 😕\n$e'),
              ),
              data: (vehicles) {
                if (vehicles.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Text('No vehicles yet. Admin can add some soon.'),
                  );
                }
                return SizedBox(
                  height: 290,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: vehicles.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) => StaggeredItem(
                      index: index,
                      child: SizedBox(
                        width: 220,
                        child: VehicleCard(vehicle: vehicles[index]),
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}