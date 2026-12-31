import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/app_loader.dart';
import 'package:drivex/features/admin/providers/admin_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard 📊')),
      body: statsAsync.when(
        loading: () => const AppLoader(message: 'Loading stats...'),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (stats) {
          final width = MediaQuery.of(context).size.width;
          final crossCount = width >= 900 ? 4 : 2;
          return GridView.count(
            padding: const EdgeInsets.all(AppSpacing.md),
            crossAxisCount: crossCount,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.35,
            children: [
              _StatCard(
                icon: Icons.directions_car,
                title: 'Vehicles',
                value: '${stats.totalVehicles}',
                color: AppColors.primary,
              ),
              _StatCard(
                icon: Icons.event_available,
                title: 'Active bookings',
                value: '${stats.activeBookings}',
                color: AppColors.secondary,
              ),
              _StatCard(
                icon: Icons.pending_actions,
                title: 'Pending',
                value: '${stats.pendingBookings}',
                color: AppColors.warning,
              ),
              _StatCard(
                icon: Icons.attach_money,
                title: 'Revenue',
                value: '\$${stats.revenue.toStringAsFixed(0)}',
                color: AppColors.success,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}