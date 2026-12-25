import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drivex/features/bookings/data/booking.dart';

class BookingsRepository {
  BookingsRepository._();

  static final _client = Supabase.instance.client;

  static String? get _userId => _client.auth.currentUser?.id;

  /// Check if a vehicle is free for the given dates.
  static Future<bool> checkAvailability({
    required String vehicleId,
    required DateTime start,
    required DateTime end,
  }) async {
    final result = await _client.rpc(
      'check_vehicle_availability',
      params: {
        'p_vehicle_id': vehicleId,
        'p_start_date': start.toIso8601String().split('T').first,
        'p_end_date': end.toIso8601String().split('T').first,
      },
    );
    return result as bool;
  }

  /// Creates a booking. Returns the new booking id.
  /// Throws if dates overlap or vehicle not available.
  static Future<String> createBooking({
    required String vehicleId,
    required DateTime start,
    required DateTime end,
    required String pickupLocation,
    required double totalPrice,
  }) async {
    final uid = _userId;
    if (uid == null) {
      throw StateError('Not logged in');
    }

    final available = await checkAvailability(
      vehicleId: vehicleId,
      start: start,
      end: end,
    );
    if (!available) {
      throw StateError('Vehicle is not available for those dates');
    }

    final inserted = await _client
        .from('bookings')
        .insert({
          'user_id': uid,
          'vehicle_id': vehicleId,
          'start_date': start.toIso8601String().split('T').first,
          'end_date': end.toIso8601String().split('T').first,
          'pickup_location': pickupLocation,
          'total_price': totalPrice,
          'status': 'pending',
        })
        .select('id')
        .single();

    return inserted['id'] as String;
  }

  /// Fetches the current user's bookings, newest first, with vehicle info joined.
  static Future<List<Booking>> fetchMyBookings() async {
    final uid = _userId;
    if (uid == null) return [];
    final rows = await _client
        .from('bookings')
        .select('*, vehicles(name, brand, images)')
        .eq('user_id', uid)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((r) => Booking.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Cancel a booking (customer can cancel pending/approved).
  static Future<void> cancelBooking(String bookingId) async {
    await _client
        .from('bookings')
        .update({'status': 'cancelled'})
        .eq('id', bookingId);
  }
}