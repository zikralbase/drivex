import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/admin/data/admin_repository.dart';
import 'package:drivex/features/bookings/data/booking.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) async {
  return AdminRepository.fetchStats();
});

final adminBookingsProvider =
    FutureProvider.autoDispose<List<Booking>>((ref) async {
  return AdminRepository.fetchAllBookings();
});

final adminVehiclesProvider =
    FutureProvider.autoDispose<List<Vehicle>>((ref) async {
  return AdminRepository.fetchAllVehicles();
});