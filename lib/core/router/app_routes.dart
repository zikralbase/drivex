/// All route paths in one place.
/// Use these constants everywhere instead of raw strings.
class AppRoutes {
  AppRoutes._();

  // Auth
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  // Customer shell tabs
  static const String home = '/home';
  static const String vehicles = '/vehicles';
  static const String bookings = '/bookings';
  static const String favorites = '/favorites';
  static const String chat = '/chat';
  static const String profile = '/profile';

  // Detail pages (outside shell)
  static const String vehicleDetail = '/vehicles/:id';

  // Admin
  static const String adminDashboard = '/admin';
  static const String adminVehicles = '/admin/vehicles';
  static const String adminBookings = '/admin/bookings';
}