import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads and writes the current user's favorites.
class FavoritesRepository {
  FavoritesRepository._();

  static final _client = Supabase.instance.client;

  static String? get _userId => _client.auth.currentUser?.id;

  /// Returns the set of vehicle ids the current user has favorited.
  static Future<Set<String>> fetchFavoriteIds() async {
    final uid = _userId;
    if (uid == null) return {};
    final rows = await _client
        .from('favorites')
        .select('vehicle_id')
        .eq('user_id', uid);
    return (rows as List<dynamic>)
        .map((r) => (r as Map<String, dynamic>)['vehicle_id'] as String)
        .toSet();
  }

  /// Returns true if the given vehicle is favorited by the current user.
  static Future<bool> isFavorite(String vehicleId) async {
    final uid = _userId;
    if (uid == null) return false;
    final row = await _client
        .from('favorites')
        .select('id')
        .eq('user_id', uid)
        .eq('vehicle_id', vehicleId)
        .maybeSingle();
    return row != null;
  }

  /// Adds a favorite (no-op if it already exists thanks to unique constraint).
  static Future<void> addFavorite(String vehicleId) async {
    final uid = _userId;
    if (uid == null) return;
    await _client.from('favorites').insert({
      'user_id': uid,
      'vehicle_id': vehicleId,
    });
  }

  /// Removes a favorite.
  static Future<void> removeFavorite(String vehicleId) async {
    final uid = _userId;
    if (uid == null) return;
    await _client
        .from('favorites')
        .delete()
        .eq('user_id', uid)
        .eq('vehicle_id', vehicleId);
  }

  /// Toggles a favorite and returns the new state.
  static Future<bool> toggle(String vehicleId) async {
    if (await isFavorite(vehicleId)) {
      await removeFavorite(vehicleId);
      return false;
    } else {
      await addFavorite(vehicleId);
      return true;
    }
  }
}