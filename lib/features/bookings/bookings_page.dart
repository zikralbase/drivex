import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/core/widgets/skeletons.dart';
import 'package:drivex/core/widgets/staggered_item.dart';
import 'package:drivex/features/bookings/data/booking.dart';
import 'package:drivex/features/bookings/data/bookings_repository.dart';
import 'package:drivex/features/bookings/providers/bookings_providers.dart';

class BookingsPage extends ConsumerWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: bookingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: 4,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) => const SizedBox(
            height: 140,
            child: VehicleCardSkeleton(),
          ),
        ),
        error: (e, _) => Center(
          child: Text('Could not load bookings 😕\n$e'),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return const EmptyState(
              emoji: '📅',
              title: 'No bookings yet',
              message: 'Browse vehicles and book your first ride!',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myBookingsProvider);
              await ref.read(myBookingsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: bookings.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => StaggeredItem(
                index: index,
                child: _BookingCard(booking: bookings[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  Color _statusColor() {
    switch (booking.status) {
      case 'approved':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'rejected':
      case 'cancelled':
        return AppColors.error;
      case 'completed':
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }

  Color _paymentColor() {
    switch (booking.paymentStatus) {
      case 'paid':
        return AppColors.success;
      case 'refunded':
        return AppColors.secondary;
      default:
        return AppColors.warning;
    }
  }

  String _statusLabel() {
    return booking.status[0].toUpperCase() + booking.status.substring(1);
  }

  String _paymentLabel() {
    switch (booking.paymentStatus) {
      case 'paid':
        return 'Paid ✅';
      case 'refunded':
        return 'Refunded ↩️';
      default:
        return 'Unpaid';
    }
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final canCancel =
        booking.status == 'pending' || booking.status == 'approved';
    final canPayOnline = booking.status == 'approved' &&
        !booking.isPaid &&
        booking.paymentMethod == 'card';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 110,
                height: 90,
                child: booking.vehicleImage != null
                    ? CachedNetworkImage(
                        imageUrl: booking.vehicleImage!,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.lightSurfaceVariant,
                          child: const Icon(Icons.directions_car),
                        ),
                      )
                    : Container(
                        color: AppColors.lightSurfaceVariant,
                        child: const Icon(Icons.directions_car),
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.displayVehicle.isEmpty
                        ? 'Vehicle'
                        : booking.displayVehicle,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(booking.startDate)} → ${_formatDate(booking.endDate)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    '${booking.days} day${booking.days == 1 ? '' : 's'} • ${booking.pickupLocation}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor().withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _statusLabel(),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: _statusColor(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _paymentColor().withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _paymentLabel(),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: _paymentColor(),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '\$${booking.totalPrice.toStringAsFixed(0)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (canPayOnline) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.payments_outlined, size: 18),
                        label: const Text('Pay now 💳'),
                        onPressed: () async {
                          await BookingsRepository.markAsPaid(
                              booking.id, 'card');
                          ref.invalidate(myBookingsProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Payment completed 💳✅'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                  if (canCancel) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text('Cancel'),
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Cancel booking?'),
                              content: const Text(
                                'This will cancel your reservation. You can always book again. 🚗',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Keep it'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Cancel booking'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await BookingsRepository.cancelBooking(booking.id);
                            ref.invalidate(myBookingsProvider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Booking cancelled 🚫'),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}