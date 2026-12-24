import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:drivex/core/router/app_routes.dart';
import 'package:drivex/core/router/app_shell.dart';
import 'package:drivex/features/home/home_page.dart';
import 'package:drivex/features/vehicles/vehicles_page.dart';
import 'package:drivex/features/bookings/bookings_page.dart';
import 'package:drivex/features/favorites/favorites_page.dart';
import 'package:drivex/features/chat/chat_page.dart';
import 'package:drivex/features/profile/profile_page.dart';
import 'package:drivex/features/splash/splash_page.dart';

/// The app router.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    // Splash (no shell)
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),

    // Customer shell with 6 tabs
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.vehicles,
              builder: (context, state) => const VehiclesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.bookings,
              builder: (context, state) => const BookingsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.favorites,
              builder: (context, state) => const FavoritesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.chat,
              builder: (context, state) => const ChatPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
  ],
);