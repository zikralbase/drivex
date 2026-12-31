import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drivex/features/bookings/data/booking.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

class AdminStats {
  const AdminStats({
    required this.totalVehicles,
    required this.activeBookings,
    required this.pendingBookings,
    required this.revenue,
  });

  final int totalVehicles;
  final int activeBookings;
  final int pendingBookings;
  final double revenue;
}

class AdminRepository {
  AdminRepository._();

  static final _client = Supabase.instance.client;

  static Future<AdminStats> fetchStats() async {
    final vehicles = await _client
        .from('vehicles')
        .select('id')
        .eq('is_active', true);

    final activeBookings = await _client
        .from('bookings')
        .select('id')
        .inFilter('status', ['approved', 'pending']);

    final pendingBookings = await _client
        .from('bookings')
        .select('id')
        .eq('status', 'pending');

    final completedBookings = await _client
        .from('bookings')
        .select('total_price')
        .eq('status', 'completed');

    double revenue = 0;
    for (final row in (completedBookings as List<dynamic>)) {
      final price = (row as Map<String, dynamic>)['total_price'];
      if (price is num) revenue += price.toDouble();
    }

    return AdminStats(
      totalVehicles: (vehicles as List<dynamic>).length,
      activeBookings: (activeBookings as List<dynamic>).length,
      pendingBookings: (pendingBookings as List<dynamic>).length,
      revenue: revenue,
    );
  }

  static Future<List<Booking>> fetchAllBookings() async {
    final rows = await _client
        .from('bookings')
        .select('*, vehicles(name, brand, images)')
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((r) => Booking.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  static Future<void> updateBookingStatus(String bookingId, String status) async {
    final update = <String, dynamic>{'status': status};
    if (status == 'cancelled') {
      // refund if paid
      final row = await _client
          .from('bookings')
          .select('payment_status')
          .eq('id', bookingId)
          .maybeSingle();
      if (row != null && row['payment_status'] == 'paid') {
        update['payment_status'] = 'refunded';
      }
    }
    await _client.from('bookings').update(update).eq('id', bookingId);
  }

  // Vehicle CRUD
  static Future<void> addVehicle(Map<String, dynamic> data) async {
    await _client.from('vehicles').insert(data);
  }

  static Future<void> updateVehicle(String id, Map<String, dynamic> data) async {
    await _client.from('vehicles').update(data).eq('id', id);
  }

  static Future<void> deleteVehicle(String id) async {
    await _client.from('vehicles').delete().eq('id', id);
  }

  static Future<List<Vehicle>> fetchAllVehicles() async {
    final rows = await _client
        .from('vehicles')
        .select()
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((r) => Vehicle.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  static Future<String> uploadVehicleImage(Uint8List bytes, String fileName) async {
    final path = 'vehicles/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    await _client.storage.from('vehicle-images').uploadBinary(path, bytes);
    return _client.storage.from('vehicle-images').getPublicUrl(path);
  }
}