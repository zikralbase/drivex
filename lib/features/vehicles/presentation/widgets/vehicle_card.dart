import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/router/app_routes.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/features/favorites/data/favorites_repository.dart';
import 'package:drivex/features/favorites/providers/favorites_providers.dart';
import 'package:drivex/features/reviews/presentation/widgets/star_rating.dart';
import 'package:drivex/features/reviews/providers/reviews_providers.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

class VehicleCard extends ConsumerStatefulWidget {
  const VehicleCard({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  ConsumerState<VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends ConsumerState<VehicleCard> {
  bool _busy = false;

  Future<void> _toggleFavorite() async {
    if (_busy) return;
    _busy = true;
    try {
      await FavoritesRepository.toggle(widget.vehicle.id);
      ref.invalidate(favoriteIdsProvider);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final vehicle = widget.vehicle;

    final favoriteIds = ref.watch(favoriteIdsProvider).value ?? <String>{};
    final isFavorite = favoriteIds.contains(vehicle.id);

    final summaries = ref.watch(allReviewSummariesProvider).value ?? {};
    final summary = summaries[vehicle.id];

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          context.push('${AppRoutes.vehicles}/${vehicle.id}');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: vehicle.primaryImage != null
                      ? Hero(
                          tag: 'vehicle-image-${vehicle.id}',
                          child: CachedNetworkImage(
                            imageUrl: vehicle.primaryImage!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: isDark
                                  ? AppColors.darkSurfaceVariant
                                  : AppColors.lightSurfaceVariant,
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: isDark
                                  ? AppColors.darkSurfaceVariant
                                  : AppColors.lightSurfaceVariant,
                              child: const Center(
                                child: Icon(Icons.directions_car, size: 48),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: isDark
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                          child: const Center(
                            child: Icon(Icons.directions_car, size: 48),
                          ),
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _toggleFavorite,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? AppColors.error : Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      vehicle.type.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.displayName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${vehicle.modelYear ?? '—'} • ${vehicle.seats} seats',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (summary != null && summary.count > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        StarRating(rating: summary.average, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '${summary.average.toStringAsFixed(1)} (${summary.count})',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _SpecChip(
                        icon: Icons.local_gas_station_outlined,
                        label: vehicle.fuel,
                      ),
                      _SpecChip(
                        icon: Icons.settings_outlined,
                        label: vehicle.transmission,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        '\$${vehicle.pricePerDay.toStringAsFixed(0)}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ' / day',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: theme.textTheme.bodyMedium?.color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}