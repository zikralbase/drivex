import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/shimmer_box.dart';

/// Skeleton for a vehicle card — used while vehicle data loads.
class VehicleCardSkeleton extends StatelessWidget {
  const VehicleCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 16 / 10,
            child: ShimmerBox(height: double.infinity, radius: 0),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerBox(width: 140, height: 16),
                SizedBox(height: 8),
                ShimmerBox(width: 90, height: 12),
                SizedBox(height: 12),
                ShimmerBox(width: 120, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Responsive grid of skeletons.
class VehicleGridSkeleton extends StatelessWidget {
  const VehicleGridSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100
        ? 4
        : width >= 700
            ? 3
            : 2;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) => const VehicleCardSkeleton(),
    );
  }
}