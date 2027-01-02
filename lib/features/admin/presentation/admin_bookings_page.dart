import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/features/admin/data/admin_repository.dart';
import 'package:drivex/features/admin/providers/admin_providers.dart';
import 'package:drivex/features/bookings/data/booking.dart';
import 'package:drivex/features/bookings/data/bookings_repository.dart';

class AdminBookingsPage extends ConsumerWidget {
  const AdminBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(adminBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Bookings 📅')),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (bookings) {
          if (bookings.isEmpty) {
            return const EmptyState(
              emoji: '📭',
              title: 'No bookings yet',
              message: 'Reservations will appear here once customers book.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: bookings.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final b = bookings[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              b.displayVehicle.isEmpty
                                  ? 'Vehicle'
                                  : b.displayVehicle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          _StatusBadge(status: b.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dates: ${b.startDate.toString().substring(0, 10)} → ${b.endDate.toString().substring(0, 10)}',
                      ),
                      Text('Pickup: ${b.pickupLocation}'),
                      Text('Total: \$${b.totalPrice.toStringAsFixed(2)}'),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _PaymentBadge(status: b.paymentStatus),
                          if (b.paymentMethod != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              b.paymentMethod == 'cash_on_pickup'
                                  ? 'Cash on pickup'
                                  : 'Card (in-app)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (b.status == 'pending') ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check),
                                label: const Text('Approve'),
                                onPressed: () async {
                                  await AdminRepository.updateBookingStatus(
                                      b.id, 'approved');
                                  ref.invalidate(adminBookingsProvider);
                                  ref.invalidate(adminStatsProvider);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.close),
                                label: const Text('Reject'),
                                onPressed: () async {
                                  await AdminRepository.updateBookingStatus(
                                      b.id, 'rejected');
                                  ref.invalidate(adminBookingsProvider);
                                  ref.invalidate(adminStatsProvider);
                                },
                              ),
                            ),
                          ],
                        ),
                      ] else if (b.status == 'approved') ...[
                        if (!b.isPaid) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.payments_outlined),
                              label: const Text('Mark paid 💵'),
                              onPressed: () async {
                                final method =
                                    b.paymentMethod ?? 'cash_on_pickup';
                                await BookingsRepository.markAsPaid(
                                    b.id, method);
                                ref.invalidate(adminBookingsProvider);
                                ref.invalidate(adminStatsProvider);
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.done_all),
                                label: const Text('Complete'),
                                onPressed: () async {
                                  await AdminRepository.updateBookingStatus(
                                      b.id, 'completed');
                                  ref.invalidate(adminBookingsProvider);
                                  ref.invalidate(adminStatsProvider);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.cancel),
                                label: const Text('Cancel'),
                                onPressed: () async {
                                  await AdminRepository.updateBookingStatus(
                                      b.id, 'cancelled');
                                  ref.invalidate(adminBookingsProvider);
                                  ref.invalidate(adminStatsProvider);
                                },
                              ),
                            ),
                          ],
                        ),
                      ] else if (b.status == 'completed' && !b.isPaid) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.payments_outlined),
                            label: const Text('Mark paid 💵'),
                            onPressed: () async {
                              final method =
                                  b.paymentMethod ?? 'cash_on_pickup';
                              await BookingsRepository.markAsPaid(b.id, method);
                              ref.invalidate(adminBookingsProvider);
                              ref.invalidate(adminStatsProvider);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'approved':
        color = AppColors.success;
        break;
      case 'pending':
        color = AppColors.warning;
        break;
      case 'completed':
        color = AppColors.secondary;
        break;
      case 'rejected':
      case 'cancelled':
        color = AppColors.error;
        break;
      default:
        color = AppColors.primary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status[0].toUpperCase() + status.substring(1),
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  const _PaymentBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case 'paid':
        color = AppColors.success;
        label = 'Paid ✅';
        break;
      case 'refunded':
        color = AppColors.secondary;
        label = 'Refunded ↩️';
        break;
      default:
        color = AppColors.warning;
        label = 'Unpaid';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}