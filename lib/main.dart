import 'package:material_ui/material_ui.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/theme/app_theme.dart';
import 'package:drivex/core/theme/theme_controller.dart';

void main() {
  runApp(const DriveXApp());
}

class DriveXApp extends StatelessWidget {
  const DriveXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'DriveX',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          home: const DesignSystemPreviewPage(),
        );
      },
    );
  }
}

/// A temporary page to visually verify our design system.
/// We'll replace this with the real home screen in Phase 4.
class DesignSystemPreviewPage extends StatelessWidget {
  const DesignSystemPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DriveX 🚗 Design System'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: ThemeController.toggle,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Typography', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Display Large', style: theme.textTheme.displayLarge),
          const SizedBox(height: AppSpacing.xs),
          Text('Headline Medium', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text('Title Large', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text('Title Medium', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text('Body Large — the quick brown fox jumps over the lazy dog.',
              style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.xs),
          Text('Body Medium — secondary text style.',
              style: theme.textTheme.bodyMedium),

          const SizedBox(height: AppSpacing.lg),
          Text('Buttons', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Primary Button'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () {},
            child: const Text('Outlined Button'),
          ),

          const SizedBox(height: AppSpacing.lg),
          Text('Cards', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vehicle Card Placeholder',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text('This card uses our CardTheme automatically.',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          Text('Status Colors', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          const Row(
            children: [
              _StatusDot(color: AppColors.success, label: 'Success'),
              SizedBox(width: AppSpacing.md),
              _StatusDot(color: AppColors.warning, label: 'Warning'),
              SizedBox(width: AppSpacing.md),
              _StatusDot(color: AppColors.error, label: 'Error'),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),
          Text('Input', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Search vehicles...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label),
      ],
    );
  }
}