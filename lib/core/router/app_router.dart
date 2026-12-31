import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drivex/core/router/app_routes.dart';
import 'package:drivex/core/router/app_shell.dart';
import 'package:drivex/features/admin/presentation/admin_bookings_page.dart';
import 'package:drivex/features/admin/presentation/admin_dashboard_page.dart';
import 'package:drivex/features/admin/presentation/admin_shell.dart';
import 'package:drivex/features/admin/presentation/admin_vehicles_page.dart';
import 'package:drivex/features/auth/data/auth_service.dart';
import 'package:drivex/features/auth/presentation/forgot_password_page.dart';
import 'package:drivex/features/auth/presentation/login_page.dart';
import 'package:drivex/features/auth/presentation/signup_page.dart';
import 'package:drivex/features/bookings/bookings_page.dart';
import 'package:drivex/features/chat/chat_page.dart';
import 'package:drivex/features/favorites/favorites_page.dart';
import 'package:drivex/features/home/home_page.dart';
import 'package:drivex/features/profile/profile_page.dart';
import 'package:drivex/features/splash/splash_page.dart';
import 'package:drivex/features/vehicles/presentation/vehicle_details_page.dart';
import 'package:drivex/features/vehicles/vehicles_page.dart';

/// Smooth fade + slide-up page transition used on pushed routes.
CustomTransitionPage<T> _fadeUpPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curve =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

GoRouter? _router;

/// Lazily-built router so Supabase is initialized (in main) before this is created.
GoRouter get appRouter {
  _router ??= GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) async {
      final loggedIn = AuthService.isLoggedIn;
      final location = state.matchedLocation;
      final isAuthRoute = location == AppRoutes.login ||
          location == AppRoutes.signup ||
          location == AppRoutes.forgotPassword;
      final isSplash = location == AppRoutes.splash;
      final isAdminRoute = location.startsWith('/admin');

      // Still on splash - let the splash page handle its own navigation
      if (isSplash) return null;

      // Not logged in and not on an auth page -> go to login
      if (!loggedIn && !isAuthRoute) return AppRoutes.login;

      // Logged in and on an auth page -> go to role-appropriate home
      if (loggedIn && isAuthRoute) {
        final role = await AuthService.currentRole();
        return role == 'admin' ? AppRoutes.adminDashboard : AppRoutes.home;
      }

      // Admin route guard: only admins can access /admin/*
      if (isAdminRoute) {
        if (!loggedIn) return AppRoutes.login;
        final role = await AuthService.currentRole();
        if (role != 'admin') return AppRoutes.home;
      }

      // If logged in as admin and trying to view customer home, send to admin dashboard
      if (loggedIn && location == AppRoutes.home) {
        final role = await AuthService.currentRole();
        if (role == 'admin') return AppRoutes.adminDashboard;
      }

      return null;
    },
    refreshListenable: _AuthRefreshNotifier(),
    routes: [
      // ── Auth ────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadeUpPage(
          key: state.pageKey,
          child: const SplashPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _fadeUpPage(
          key: state.pageKey,
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) => _fadeUpPage(
          key: state.pageKey,
          child: const SignupPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => _fadeUpPage(
          key: state.pageKey,
          child: const ForgotPasswordPage(),
        ),
      ),

      // ── Vehicle details (full screen, outside shell) ─────────
      GoRoute(
        path: '${AppRoutes.vehicles}/:id',
        pageBuilder: (context, state) => _fadeUpPage(
          key: state.pageKey,
          child: VehicleDetailsPage(
            vehicleId: state.pathParameters['id']!,
          ),
        ),
      ),

      // ── Customer shell (6 tabs) ──────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.vehicles,
              builder: (context, state) => const VehiclesPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.bookings,
              builder: (context, state) => const BookingsPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.favorites,
              builder: (context, state) => const FavoritesPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.chat,
              builder: (context, state) => const ChatPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfilePage(),
            ),
          ]),
        ],
      ),

      // ── Admin shell (3 tabs) ─────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AdminShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminDashboard,
              builder: (context, state) => const AdminDashboardPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminVehicles,
              builder: (context, state) => const AdminVehiclesPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminBookings,
              builder: (context, state) => const AdminBookingsPage(),
            ),
          ]),
        ],
      ),
    ],
  );
  return _router!;
}

/// Listens to auth state changes so go_router re-runs redirect on login/logout.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }
}