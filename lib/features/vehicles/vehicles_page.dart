import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/core/widgets/skeletons.dart';
import 'package:drivex/core/widgets/staggered_item.dart';
import 'package:drivex/features/vehicles/presentation/widgets/filter_sheet.dart';
import 'package:drivex/features/vehicles/presentation/widgets/vehicle_card.dart';
import 'package:drivex/features/vehicles/providers/vehicle_providers.dart';

class VehiclesPage extends ConsumerStatefulWidget {
  const VehiclesPage({super.key});

  @override
  ConsumerState<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends ConsumerState<VehiclesPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(vehicleFiltersProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          IconButton(
            tooltip: 'Filters',
            icon: const Icon(Icons.tune),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const FilterSheet(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by name or brand...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(vehicleFiltersProvider.notifier)
                              .update((f) => f.copyWith(query: ''));
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                setState(() {});
                ref
                    .read(vehicleFiltersProvider.notifier)
                    .update((f) => f.copyWith(query: v));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (filters.type != null)
                          _ActiveChip(
                            label: filters.type!,
                            onRemove: () {
                              ref.read(vehicleFiltersProvider.notifier).update(
                                  (f) => f.copyWith(clearType: true));
                            },
                          ),
                        if (filters.fuel != null)
                          _ActiveChip(
                            label: filters.fuel!,
                            onRemove: () {
                              ref.read(vehicleFiltersProvider.notifier).update(
                                  (f) => f.copyWith(clearFuel: true));
                            },
                          ),
                        if (filters.transmission != null)
                          _ActiveChip(
                            label: filters.transmission!,
                            onRemove: () {
                              ref.read(vehicleFiltersProvider.notifier).update(
                                  (f) => f.copyWith(clearTransmission: true));
                            },
                          ),
                        if (filters.minSeats != null)
                          _ActiveChip(
                            label: '${filters.minSeats}+ seats',
                            onRemove: () {
                              ref.read(vehicleFiltersProvider.notifier).update(
                                  (f) => f.copyWith(clearMinSeats: true));
                            },
                          ),
                        if (filters.maxPrice != null)
                          _ActiveChip(
                            label: '< \$${filters.maxPrice!.toStringAsFixed(0)}',
                            onRemove: () {
                              ref.read(vehicleFiltersProvider.notifier).update(
                                  (f) => f.copyWith(clearMaxPrice: true));
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: filters.sortBy,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'newest', child: Text('Newest')),
                    DropdownMenuItem(
                        value: 'price_asc', child: Text('Price ↑')),
                    DropdownMenuItem(
                        value: 'price_desc', child: Text('Price ↓')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(vehicleFiltersProvider.notifier)
                          .update((f) => f.copyWith(sortBy: v));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: vehiclesAsync.when(
              loading: () => const VehicleGridSkeleton(itemCount: 6),
              error: (e, _) => Center(
                child: Text('Could not load vehicles 😕\n$e'),
              ),
              data: (vehicles) {
                if (vehicles.isEmpty) {
                  return EmptyState(
                    emoji: '🚗',
                    title: 'No vehicles found',
                    message: 'Try adjusting your filters or search.',
                    actionLabel: 'Clear all',
                    onAction: () {
                      _searchCtrl.clear();
                      ref.read(vehicleFiltersProvider.notifier).reset();
                      setState(() {});
                    },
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
                  itemBuilder: (context, index) {
                    final v = vehicles[index];
                    return StaggeredItem(
                      index: index,
                      child: VehicleCard(vehicle: v),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(label),
        onDeleted: onRemove,
      ),
    );
  }
}