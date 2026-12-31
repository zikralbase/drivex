import 'package:material_ui/material_ui.dart';

/// Read-only or interactive star rating widget.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.size = 16,
    this.onChanged,
  });

  final double rating;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final interactive = onChanged != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = rating >= i + 0.75;
        final half = !filled && rating >= i + 0.25;
        final icon = filled
            ? Icons.star_rounded
            : half
                ? Icons.star_half_rounded
                : Icons.star_border_rounded;
        final widget = Icon(
          icon,
          size: size,
          color: const Color(0xFFF59E0B),
        );
        if (!interactive) return widget;
        return GestureDetector(
          onTap: () => onChanged!(i + 1),
          child: Padding(
            padding: const EdgeInsets.only(right: 2),
            child: widget,
          ),
        );
      }),
    );
  }
}