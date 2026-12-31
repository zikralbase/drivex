import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drivex/features/reviews/data/review.dart';

class ReviewsRepository {
  ReviewsRepository._();

  static final _client = Supabase.instance.client;

  static String? get _userId => _client.auth.currentUser?.id;

  /// Fetch all reviews for a vehicle, joined with reviewer profile name.
  static Future<List<Review>> fetchForVehicle(String vehicleId) async {
    final rows = await _client
        .from('reviews')
        .select('*, profiles(full_name)')
        .eq('vehicle_id', vehicleId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((r) => Review.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  /// Fetch average rating summary for a vehicle.
  static Future<ReviewSummary> fetchSummary(String vehicleId) async {
    final rows = await _client
        .from('reviews')
        .select('rating')
        .eq('vehicle_id', vehicleId);

    final list = rows as List<dynamic>;
    if (list.isEmpty) {
      return const ReviewSummary(average: 0, count: 0);
    }
    double sum = 0;
    for (final row in list) {
      sum += ((row as Map<String, dynamic>)['rating'] as num).toDouble();
    }
    return ReviewSummary(average: sum / list.length, count: list.length);
  }

  /// Submit or update a review by the current user for a vehicle.
  static Future<void> upsertReview({
    required String vehicleId,
    required int rating,
    String? comment,
  }) async {
    final uid = _userId;
    if (uid == null) throw StateError('Not logged in');

    await _client.from('reviews').upsert(
      {
        'user_id': uid,
        'vehicle_id': vehicleId,
        'rating': rating,
        'comment': comment?.trim().isEmpty == true ? null : comment?.trim(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id,vehicle_id',
    );
  }

  /// Delete the current user's review for a vehicle.
  static Future<void> deleteMyReview(String vehicleId) async {
    final uid = _userId;
    if (uid == null) return;
    await _client
        .from('reviews')
        .delete()
        .eq('user_id', uid)
        .eq('vehicle_id', vehicleId);
  }

  /// Fetch all ratings grouped by vehicle for showing stars on cards.
  static Future<Map<String, ReviewSummary>> fetchAllSummaries() async {
    final rows = await _client.from('reviews').select('vehicle_id, rating');
    final Map<String, List<int>> grouped = {};
    for (final row in (rows as List<dynamic>)) {
      final map = row as Map<String, dynamic>;
      final vid = map['vehicle_id'] as String;
      final rating = (map['rating'] as num).toInt();
      grouped.putIfAbsent(vid, () => []).add(rating);
    }
    final result = <String, ReviewSummary>{};
    grouped.forEach((vid, ratings) {
      final sum = ratings.fold<int>(0, (a, b) => a + b);
      result[vid] = ReviewSummary(
        average: sum / ratings.length,
        count: ratings.length,
      );
    });
    return result;
  }
}