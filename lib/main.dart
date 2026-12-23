import 'package:flutter/material.dart';
import 'package:drivex/core/constants/app_spacing.dart';
import 'package:drivex/core/theme/app_colors.dart';
import 'package:drivex/core/theme/app_theme.dart';
import 'package:drivex/core/theme/theme_controller.dart';
import 'package:drivex/core/widgets/app_button.dart';
import 'package:drivex/core/widgets/app_card.dart';
import 'package:drivex/core/widgets/app_loader.dart';
import 'package:drivex/core/widgets/app_text_field.dart';
import 'package:drivex/core/widgets/empty_state.dart';
import 'package:drivex/core/widgets/skeletons.dart';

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
          home: const WidgetShowcasePage(),
        );
      },
    );
  }
}

class WidgetShowcasePage extends StatelessWidget {
  const WidgetShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DriveX 🚗 Widget Showcase'),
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
          Text('Buttons', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          AppButton(label: 'Primary', onPressed: () {}),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'With Icon',
            icon: Icons.add,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Loading',
            isLoading: true,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Outlined',
            variant: AppButtonVariant.outlined,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Text Button',
            variant: AppButtonVariant.text,
            onPressed: () {},
          ),

          const SizedBox(height: AppSpacing.xl),
          Text('Text Fields', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          const AppTextField(
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          const AppTextField(
            label: 'Password',
            hint: '••••••••',
            obscureText: true,
            prefixIcon: Icons.lock_outline,
          ),

          const SizedBox(height: AppSpacing.xl),
          Text('Cards', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            onTap: () {},
            child: Row(
              children: [
                const Icon(Icons.directions_car, size: 32),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Toyota Camry',
                          style: theme.textTheme.titleMedium),
                      Text('$45 / day',
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          Text('Skeleton Loader', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(height: 300, child: const VehicleCardSkeleton()),

          const SizedBox(height: AppSpacing.xl),
          Text('Empty State', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: EmptyState(
              emoji: '🚗',
              title: 'No vehicles found',
              message: 'Try adjusting your filters or check back later.',
              actionLabel: 'Clear filters',
              onAction: () {},
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          Text('Loader', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          const SizedBox(
            height: 120,
            child: AppLoader(message: 'Loading vehicles...'),
          ),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}