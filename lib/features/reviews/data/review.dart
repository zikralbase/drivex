/// A row from the reviews table, optionally joined with profile name.
class Review {
  const Review({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.userName,
  });

  final String id;
  final String userId;
  final String vehicleId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String? userName;

  factory Review.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'] as Map<String, dynamic>?;
    return Review(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      vehicleId: json['vehicle_id'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      userName: profile?['full_name'] as String?,
    );
  }
}

/// Summary stats for a vehicle.
class ReviewSummary {
  const ReviewSummary({
    required this.average,
    required this.count,
  });

  final double average;
  final int count;
}