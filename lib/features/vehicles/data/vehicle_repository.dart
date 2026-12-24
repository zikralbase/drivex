import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drivex/features/vehicles/data/vehicle.dart';

/// Handles all vehicle queries against Supabase.
class VehicleRepository {
  VehicleRepository._();

  static final _client = Supabase.instance.client;

  /// Fetch active vehicles with optional search, filters, and sorting.
  ///
  /// [query] matches name or brand (case-insensitive)
  /// [type], [fuel], [transmission] exact filters
  /// [minSeats] minimum seat count
  /// [minPrice], [maxPrice] price range
  /// [sortBy] one of: 'newest', 'price_asc', 'price_desc'
  static Future<List<Vehicle>> fetchVehicles({
    String? query,
    String? type,
    String? fuel,
    String? transmission,
    int? minSeats,
    double? minPrice,
    double? maxPrice,
    String sortBy = 'newest',
  }) async {
    dynamic request = _client
        .from('vehicles')
        .select()
        .eq('is_active', true);

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim();
      request = request.or('name.ilike.%$q%,brand.ilike.%$q%');
    }
    if (type != null) request = request.eq('type', type);
    if (fuel != null) request = request.eq('fuel', fuel);
    if (transmission != null) request = request.eq('transmission', transmission);
    if (minSeats != null) request = request.gte('seats', minSeats);
    if (minPrice != null) request = request.gte('price_per_day', minPrice);
    if (maxPrice != null) request = request.lte('price_per_day', maxPrice);

    switch (sortBy) {
      case 'price_asc':
        request = request.order('price_per_day', ascending: true);
        break;
      case 'price_desc':
        request = request.order('price_per_day', ascending: false);
        break;
      default:
        request = request.order('created_at', ascending: false);
    }

    final rows = await request;
    return (rows as List)
        .map((row) => Vehicle.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single vehicle by id (used in details page).
  static Future<Vehicle?> fetchById(String id) async {
    final row = await _client
        .from('vehicles')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;
    return Vehicle.fromJson(row);
  }

  /// Fetch only featured vehicles (newest 4) for home page.
  static Future<List<Vehicle>> fetchFeatured() async {
    final rows = await _client
        .from('vehicles')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(4);
    return (rows as List)
        .map((row) => Vehicle.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}