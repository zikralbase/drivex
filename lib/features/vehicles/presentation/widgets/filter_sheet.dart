import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/features/vehicles/providers/vehicle_providers.dart';

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key});

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late VehicleFilters _local;

  @override
  void initState() {
    super.initState();
    _local = ref.read(vehicleFiltersProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final types = ['sedan', 'suv', 'hatchback', 'van', 'pickup', 'luxury', 'electric'];
    final fuels = ['petrol', 'diesel', 'hybrid', 'electric'];
    final transmissions = ['manual', 'automatic'];
    final seats = [2, 4, 5, 7, 9];

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Filters', style: theme.textTheme.headlineMedium),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _local = const VehicleFilters(
                          sortBy: 'newest',
                        );
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              _SectionTitle('Type'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: types.map((t) {
                  final selected = _local.type == t;
                  return ChoiceChip(
                    label: Text(t),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _local = _local.copyWith(
                          type: selected ? null : t,
                          clearType: selected,
                        );
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),
              _SectionTitle('Fuel'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: fuels.map((f) {
                  final selected = _local.fuel == f;
                  return ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _local = _local.copyWith(
                          fuel: selected ? null : f,
                          clearFuel: selected,
                        );
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),
              _SectionTitle('Transmission'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: transmissions.map((t) {
                  final selected = _local.transmission == t;
                  return ChoiceChip(
                    label: Text(t),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _local = _local.copyWith(
                          transmission: selected ? null : t,
                          clearTransmission: selected,
                        );
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),
              _SectionTitle('Minimum seats'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: seats.map((s) {
                  final selected = _local.minSeats == s;
                  return ChoiceChip(
                    label: Text('$s+'),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _local = _local.copyWith(
                          minSeats: selected ? null : s,
                          clearMinSeats: selected,
                        );
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.lg),
              _SectionTitle('Max price per day'),
              Slider(
                value: (_local.maxPrice ?? 200).clamp(20, 200),
                min: 20,
                max: 200,
                divisions: 18,
                label: '\$${(_local.maxPrice ?? 200).toStringAsFixed(0)}',
                onChanged: (v) {
                  setState(() {
                    _local = _local.copyWith(maxPrice: v);
                  });
                },
              ),

              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Apply filters',
                onPressed: () {
                  ref.read(vehicleFiltersProvider.notifier).state = _local;
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}