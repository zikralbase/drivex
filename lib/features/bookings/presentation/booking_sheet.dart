import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/features/bookings/data/bookings_repository.dart';
import 'package:drivex/features/bookings/providers/bookings_providers.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

class BookingSheet extends ConsumerStatefulWidget {
  const BookingSheet({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  ConsumerState<BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends ConsumerState<BookingSheet> {
  DateTime? _start;
  DateTime? _end;
  String? _pickup;
  String _paymentMethod = 'cash_on_pickup';
  bool _checking = false;
  String? _error;

  double get _total {
    if (_start == null || _end == null) return 0;
    final days = _end!.difference(_start!).inDays;
    return days * widget.vehicle.pricePerDay;
  }

  int get _days {
    if (_start == null || _end == null) return 0;
    return _end!.difference(_start!).inDays;
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final range = await showDateRangePicker(
      context: context,
      firstDate: today.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _start != null && _end != null
          ? DateTimeRange(start: _start!, end: _end!)
          : null,
      helpText: 'Select rental dates',
      saveText: 'OK',
    );

    if (range != null) {
      setState(() {
        _start = range.start;
        _end = range.end;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_start == null || _end == null) {
      setState(() => _error = 'Please choose rental dates first.');
      return;
    }
    if (_pickup == null) {
      setState(() => _error = 'Please choose a pickup location.');
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });

    try {
      await BookingsRepository.createBooking(
        vehicleId: widget.vehicle.id,
        start: _start!,
        end: _end!,
        pickupLocation: _pickup!,
        totalPrice: _total,
        paymentMethod: _paymentMethod,
      );
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      final msg = e.toString();
      setState(() {
        _error = msg.contains('not available')
            ? '🚫 This vehicle is already booked for those dates.'
            : 'Could not create booking. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vehicle = widget.vehicle;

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
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('Book this vehicle',
                      style: theme.textTheme.headlineMedium),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                vehicle.displayName,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                '\$${vehicle.pricePerDay.toStringAsFixed(0)} / day',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Dates', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text(
                  _start != null && _end != null
                      ? '${_start!.year}-${_start!.month.toString().padLeft(2, '0')}-${_start!.day.toString().padLeft(2, '0')}  →  ${_end!.year}-${_end!.month.toString().padLeft(2, '0')}-${_end!.day.toString().padLeft(2, '0')}'
                      : 'Select dates',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _pickDates,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Pickup location', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: vehicle.pickupLocations.map((loc) {
                  final selected = _pickup == loc;
                  return ChoiceChip(
                    label: Text(loc),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _pickup = selected ? null : loc;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Payment method', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('💵 Cash on pickup'),
                    selected: _paymentMethod == 'cash_on_pickup',
                    onSelected: (_) {
                      setState(() => _paymentMethod = 'cash_on_pickup');
                    },
                  ),
                  ChoiceChip(
                    label: const Text('💳 Card (simulated)'),
                    selected: _paymentMethod == 'card',
                    onSelected: (_) {
                      setState(() => _paymentMethod = 'card');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _paymentMethod == 'cash_on_pickup'
                    ? 'Pay at the desk when you collect the car.'
                    : 'Pay in-app once the admin approves your booking.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text('Total', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      _days > 0
                          ? '\$${_total.toStringAsFixed(0)} ($_days day${_days == 1 ? '' : 's'})'
                          : '\$0',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Confirm booking',
                isLoading: _checking,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}