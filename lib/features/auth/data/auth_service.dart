import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps Supabase Auth calls so the rest of the app doesn't depend on
/// Supabase types directly. All methods throw on failure.
class AuthService {
  AuthService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;
  static bool get isLoggedIn => currentUser != null;

  // Cached role for the current session to avoid repeated DB hits on route changes.
  static String? _cachedRole;
  static String? _cachedUserId;

  static Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    clearRoleCache();
    await _client.auth.signOut();
  }

  static Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  static Future<String?> getRole() async {
    final user = currentUser;
    if (user == null) return null;
    final row = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    return row?['role'] as String?;
  }

  /// Cached role for the current session (avoids repeated DB hits on every route change).
  static Future<String?> currentRole() async {
    final user = currentUser;
    if (user == null) {
      _cachedRole = null;
      _cachedUserId = null;
      return null;
    }
    if (_cachedUserId == user.id && _cachedRole != null) {
      return _cachedRole;
    }
    final row = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    _cachedUserId = user.id;
    _cachedRole = row?['role'] as String? ?? 'customer';
    return _cachedRole;
  }

  static void clearRoleCache() {
    _cachedRole = null;
    _cachedUserId = null;
  }

  static bool get isAdminCached => _cachedRole == 'admin';
}