import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';
import 'package:drivex/features/vehicles/data/vehicle_repository.dart';

/// Filter state for the vehicles list.
class VehicleFilters {
  const VehicleFilters({
    this.query = '',
    this.type,
    this.fuel,
    this.transmission,
    this.minSeats,
    this.minPrice,
    this.maxPrice,
    this.sortBy = 'newest',
  });

  final String query;
  final String? type;
  final String? fuel;
  final String? transmission;
  final int? minSeats;
  final double? minPrice;
  final double? maxPrice;
  final String sortBy;

  bool get isEmpty =>
      query.isEmpty &&
      type == null &&
      fuel == null &&
      transmission == null &&
      minSeats == null &&
      minPrice == null &&
      maxPrice == null;

  VehicleFilters copyWith({
    String? query,
    String? type,
    String? fuel,
    String? transmission,
    int? minSeats,
    double? minPrice,
    double? maxPrice,
    String? sortBy,
    bool clearType = false,
    bool clearFuel = false,
    bool clearTransmission = false,
    bool clearMinSeats = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return VehicleFilters(
      query: query ?? this.query,
      type: clearType ? null : (type ?? this.type),
      fuel: clearFuel ? null : (fuel ?? this.fuel),
      transmission:
          clearTransmission ? null : (transmission ?? this.transmission),
      minSeats: clearMinSeats ? null : (minSeats ?? this.minSeats),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

/// Modern Riverpod 3 Notifier for filter state.
class VehicleFiltersNotifier extends Notifier<VehicleFilters> {
  @override
  VehicleFilters build() => const VehicleFilters();

  void update(VehicleFilters Function(VehicleFilters) updater) {
    state = updater(state);
  }

  void reset() {
    state = const VehicleFilters();
  }
}

final vehicleFiltersProvider =
    NotifierProvider<VehicleFiltersNotifier, VehicleFilters>(
  VehicleFiltersNotifier.new,
);

/// Async provider that re-fetches whenever filters change.
final vehiclesProvider = FutureProvider.autoDispose<List<Vehicle>>((ref) async {
  final filters = ref.watch(vehicleFiltersProvider);
  return VehicleRepository.fetchVehicles(
    query: filters.query,
    type: filters.type,
    fuel: filters.fuel,
    transmission: filters.transmission,
    minSeats: filters.minSeats,
    minPrice: filters.minPrice,
    maxPrice: filters.maxPrice,
    sortBy: filters.sortBy,
  );
});

/// Featured vehicles for the home page.
final featuredVehiclesProvider =
    FutureProvider.autoDispose<List<Vehicle>>((ref) async {
  return VehicleRepository.fetchFeatured();
});

/// Single vehicle by id (for details page).
final vehicleByIdProvider =
    FutureProvider.autoDispose.family<Vehicle?, String>((ref, id) async {
  return VehicleRepository.fetchById(id);
});