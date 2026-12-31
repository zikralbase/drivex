import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/features/reviews/data/review.dart';
import 'package:drivex/features/reviews/data/reviews_repository.dart';
import 'package:drivex/features/reviews/presentation/widgets/star_rating.dart';
import 'package:drivex/features/reviews/providers/reviews_providers.dart';

class ReviewSheet extends ConsumerStatefulWidget {
  const ReviewSheet({
    super.key,
    required this.vehicleId,
    this.existing,
  });

  final String vehicleId;
  final Review? existing;

  @override
  ConsumerState<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends ConsumerState<ReviewSheet> {
  late int _rating;
  late final TextEditingController _commentCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.existing?.rating ?? 5;
    _commentCtrl = TextEditingController(text: widget.existing?.comment ?? '');
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ReviewsRepository.upsertReview(
        vehicleId: widget.vehicleId,
        rating: _rating,
        comment: _commentCtrl.text,
      );
      ref.invalidate(vehicleReviewsProvider(widget.vehicleId));
      ref.invalidate(reviewSummaryProvider(widget.vehicleId));
      ref.invalidate(allReviewSummariesProvider);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save review: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Write a review' : 'Edit your review',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: StarRating(
                rating: _rating.toDouble(),
                size: 36,
                onChanged: (v) => setState(() => _rating = v),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              maxLength: 400,
              decoration: const InputDecoration(
                hintText: 'Tell others about your experience...',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Submit review',
              isLoading: _saving,
              onPressed: _submit,
            ),
            if (widget.existing != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete my review'),
                onPressed: () async {
                  await ReviewsRepository.deleteMyReview(widget.vehicleId);
                  ref.invalidate(vehicleReviewsProvider(widget.vehicleId));
                  ref.invalidate(reviewSummaryProvider(widget.vehicleId));
                  ref.invalidate(allReviewSummariesProvider);
                  if (context.mounted) Navigator.pop(context, true);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}