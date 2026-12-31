import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Wraps a list item with a staggered slide-up + fade-in animation.
/// Pass [index] so each item starts a bit later than the previous one.
class StaggeredItem extends StatelessWidget {
  const StaggeredItem({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(duration: 350.ms, delay: (index * 60).ms)
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic, duration: 350.ms, delay: (index * 60).ms);
  }
}