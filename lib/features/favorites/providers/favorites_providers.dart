import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/favorites/data/favorites_repository.dart';

/// Cached set of favorited vehicle ids for the current user.
/// Invalidate with ref.invalidate(favoriteIdsProvider) after toggling.
final favoriteIdsProvider = FutureProvider.autoDispose<Set<String>>((ref) async {
  return FavoritesRepository.fetchFavoriteIds();
});