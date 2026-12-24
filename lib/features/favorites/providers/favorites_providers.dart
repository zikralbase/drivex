import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/favorites/data/favorites_repository.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';
import 'package:drivex/features/vehicles/data/vehicle_repository.dart';

/// Cached set of favorited vehicle ids for the current user.
final favoriteIdsProvider = FutureProvider.autoDispose<Set<String>>((ref) async {
  return FavoritesRepository.fetchFavoriteIds();
});

/// Fetches full vehicle details for the user's favorites.
final favoriteVehiclesProvider =
    FutureProvider.autoDispose<List<Vehicle>>((ref) async {
  final ids = await ref.watch(favoriteIdsProvider.future);
  if (ids.isEmpty) return [];
  final futures = ids.map((id) => VehicleRepository.fetchById(id)).toList();
  final vehicles = (await Future.wait(futures)).whereType<Vehicle>().toList();
  return vehicles;
});