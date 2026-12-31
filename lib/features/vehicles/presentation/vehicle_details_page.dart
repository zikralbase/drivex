import 'package:drivex/features/reviews/presentation/widgets/reviews_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/core/widgets/app_loader.dart';
import 'package:drivex/features/bookings/presentation/booking_sheet.dart';
import 'package:drivex/features/favorites/data/favorites_repository.dart';
import 'package:drivex/features/favorites/providers/favorites_providers.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';
import 'package:drivex/features/vehicles/providers/vehicle_providers.dart';

class VehicleDetailsPage extends ConsumerStatefulWidget {
  const VehicleDetailsPage({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<VehicleDetailsPage> createState() => _VehicleDetailsPageState();
}

class _VehicleDetailsPageState extends ConsumerState<VehicleDetailsPage> {
  final _pageController = PageController();
  int _currentImage = 0;
  bool _busyFavorite = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    if (_busyFavorite) return;
    _busyFavorite = true;
    try {
      await FavoritesRepository.toggle(widget.vehicleId);
      ref.invalidate(favoriteIdsProvider);
    } finally {
      _busyFavorite = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleByIdProvider(widget.vehicleId));
    final favoriteIds = ref.watch(favoriteIdsProvider).value ?? <String>{};
    final isFavorite = favoriteIds.contains(widget.vehicleId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle details'),
        actions: [
          IconButton(
            tooltip: 'Favorite',
            onPressed: _toggleFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppColors.error : null,
            ),
          ),
        ],
      ),
      body: vehicleAsync.when(
        loading: () => const AppLoader(message: 'Loading vehicle...'),
        error: (e, _) => Center(child: Text('Error loading vehicle 😕\n$e')),
        data: (vehicle) {
          if (vehicle == null) {
            return const Center(child: Text('Vehicle not found'));
          }
          return _DetailsBody(
            vehicle: vehicle,
            pageController: _pageController,
            currentImage: _currentImage,
            onPageChanged: (i) => setState(() => _currentImage = i),
          );
        },
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({
    required this.vehicle,
    required this.pageController,
    required this.currentImage,
    required this.onPageChanged,
  });

  final Vehicle vehicle;
  final PageController pageController;
  final int currentImage;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 900;

    final gallery = _Gallery(
      vehicle: vehicle,
      pageController: pageController,
      currentImage: currentImage,
      onPageChanged: onPageChanged,
      isDark: isDark,
    );

    final info = _InfoColumn(vehicle: vehicle);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: SingleChildScrollView(child: gallery)),
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: info,
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  gallery,
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: info,
                  ),
                ],
              ),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.vehicle,
    required this.pageController,
    required this.currentImage,
    required this.onPageChanged,
    required this.isDark,
  });

  final Vehicle vehicle;
  final PageController pageController;
  final int currentImage;
  final ValueChanged<int> onPageChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final images = vehicle.images.isEmpty ? <String>[] : vehicle.images;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 10,
          child: images.isEmpty
              ? Container(
                  color: isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.lightSurfaceVariant,
                  child: const Center(
                    child: Icon(Icons.directions_car, size: 64),
                  ),
                )
              : PageView.builder(
                  controller: pageController,
                  itemCount: images.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    final imageUrl = images[index];
                    final isFirst = index == 0;
                    final imageWidget = CachedNetworkImage(
                      imageUrl: imageUrl,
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
                          child: Icon(Icons.directions_car, size: 64),
                        ),
                      ),
                    );
                    return isFirst
                        ? Hero(
                            tag: 'vehicle-image-${vehicle.id}',
                            child: imageWidget,
                          )
                        : imageWidget;
                  },
                ),
        ),
        if (images.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (i) {
                final active = i == currentImage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            vehicle.type.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(vehicle.displayName, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          '${vehicle.modelYear ?? '—'} • ${vehicle.brand}',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${vehicle.pricePerDay.toStringAsFixed(0)}',
              style: theme.textTheme.displayLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(' / day', style: theme.textTheme.bodyMedium),
            ),
          ],
        ),

        Text(
          vehicle.description ?? 'No description provided for this vehicle.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        ReviewsSection(vehicleId: vehicle.id),
        const SizedBox(height: AppSpacing.xl),


        
        const SizedBox(height: AppSpacing.lg),
        Text('Specifications', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        _SpecsGrid(vehicle: vehicle),
        const SizedBox(height: AppSpacing.lg),
        Text('Pickup locations', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: vehicle.pickupLocations
              .map(
                (loc) => Chip(
                  avatar: const Icon(Icons.location_on_outlined, size: 16),
                  label: Text(loc),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Description', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          vehicle.description ?? 'No description provided for this vehicle.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Book now',
          icon: Icons.calendar_month,
          onPressed: () async {
            final booked = await showModalBottomSheet<bool>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => BookingSheet(vehicle: vehicle),
            );
            if (booked == true && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking created 🎉 Wait for approval'),
                ),
              );
            }
          },
        ),
      ],
    );
  }
}

class _SpecsGrid extends StatelessWidget {
  const _SpecsGrid({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.category_outlined, 'Type', vehicle.type),
      (Icons.event_seat_outlined, 'Seats', '${vehicle.seats}'),
      (Icons.local_gas_station_outlined, 'Fuel', vehicle.fuel),
      (Icons.settings_outlined, 'Transmission', vehicle.transmission),
      (Icons.calendar_today_outlined, 'Year', '${vehicle.modelYear ?? '—'}'),
      (Icons.branding_watermark_outlined, 'Brand', vehicle.brand),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 420 ? 3 : 2;
        final spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _SpecTile(
                    icon: item.$1,
                    label: item.$2,
                    value: item.$3,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.textTheme.bodyMedium?.color),
          const SizedBox(height: 6),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}