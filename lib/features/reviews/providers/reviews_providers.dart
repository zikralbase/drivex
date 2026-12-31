import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/features/reviews/data/review.dart';
import 'package:drivex/features/reviews/data/reviews_repository.dart';

final vehicleReviewsProvider =
    FutureProvider.autoDispose.family<List<Review>, String>((ref, vehicleId) async {
  return ReviewsRepository.fetchForVehicle(vehicleId);
});

final reviewSummaryProvider =
    FutureProvider.autoDispose.family<ReviewSummary, String>((ref, vehicleId) async {
  return ReviewsRepository.fetchSummary(vehicleId);
});

final allReviewSummariesProvider =
    FutureProvider.autoDispose<Map<String, ReviewSummary>>((ref) async {
  return ReviewsRepository.fetchAllSummaries();
});