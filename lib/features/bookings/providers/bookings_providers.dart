import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/bookings/data/booking.dart';
import 'package:drivex/features/bookings/data/bookings_repository.dart';

/// Cached list of the current user's bookings.
/// Call ref.invalidate(myBookingsProvider) after creating or cancelling.
final myBookingsProvider =
    FutureProvider.autoDispose<List<Booking>>((ref) async {
  return BookingsRepository.fetchMyBookings();
});