import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/shimmer_box.dart';

/// Skeleton for a vehicle card — used while vehicle data loads.
class VehicleCardSkeleton extends StatelessWidget {
  const VehicleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkBorder
              : AppColors.lightBorder,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(height: 160, radius: 12),
          SizedBox(height: 12),
          ShimmerBox(width: 140, height: 16),
          SizedBox(height: 8),
          ShimmerBox(width: 90, height: 12),
          SizedBox(height: 8),
          ShimmerBox(width: 60, height: 14),
        ],
      ),
    );
  }
}

/// Skeleton for a list of vehicles (grid or list).
class VehicleListSkeleton extends StatelessWidget {
  const VehicleListSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, __) => const VehicleCardSkeleton(),
    );
  }
}