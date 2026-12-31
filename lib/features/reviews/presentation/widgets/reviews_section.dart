import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/features/auth/data/auth_service.dart';
import 'package:drivex/features/reviews/data/review.dart';
import 'package:drivex/features/reviews/presentation/widgets/review_sheet.dart';
import 'package:drivex/features/reviews/presentation/widgets/star_rating.dart';
import 'package:drivex/features/reviews/providers/reviews_providers.dart';

class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reviewsAsync = ref.watch(vehicleReviewsProvider(vehicleId));
    final summaryAsync = ref.watch(reviewSummaryProvider(vehicleId));
    final currentUserId = AuthService.currentUser?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Reviews & Ratings', style: theme.textTheme.titleLarge),
            const Spacer(),
            summaryAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (summary) {
                if (summary.count == 0) return const SizedBox.shrink();
                return Row(
                  children: [
                    StarRating(rating: summary.average, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${summary.average.toStringAsFixed(1)} (${summary.count})',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        reviewsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Could not load reviews 😕\n$e'),
          data: (reviews) {
            final myReview = reviews
                .where((r) => r.userId == currentUserId)
                .cast<Review?>()
                .firstWhere((r) => true, orElse: () => null);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (reviews.isEmpty)
                  Text(
                    'No reviews yet. Be the first to share your experience! ✨',
                    style: theme.textTheme.bodyMedium,
                  )
                else
                  ...reviews.map((r) => _ReviewTile(review: r)),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  icon: Icon(myReview == null ? Icons.rate_review_outlined : Icons.edit_outlined),
                  label: Text(myReview == null ? 'Write a review' : 'Edit my review'),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => ReviewSheet(
                        vehicleId: vehicleId,
                        existing: myReview,
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                review.userName?.isNotEmpty == true ? review.userName! : 'Customer',
                style: theme.textTheme.titleMedium,
              ),
              const Spacer(),
              StarRating(rating: review.rating.toDouble(), size: 14),
            ],
          ),
          if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(review.comment!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 6),
          Text(
            review.createdAt.toString().substring(0, 10),
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.lightTextSecondary),
          ),
        ],
      ),
    );
  }
}