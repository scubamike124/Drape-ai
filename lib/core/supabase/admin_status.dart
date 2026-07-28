import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Tracks whether the signed-in user is an admin, exposed *synchronously* so the
/// router's redirect can gate routes without awaiting. `null` = not yet resolved
/// (the router parks on a loading screen until it flips to true/false).
class AdminStatus extends ChangeNotifier {
  AdminStatus._();
  static final AdminStatus instance = AdminStatus._();

  bool? _isAdmin;
  bool? get isAdmin => _isAdmin;

  /// Re-reads the `is_admin` flag for the current user. Called on every auth
  /// change (sign-in / sign-out) and once at startup.
  Future<void> refresh() async {
    final client = Supabase.instance.client;
    final uid = client.auth.currentUser?.id;
    if (uid == null) {
      _set(null);
      return;
    }
    try {
      final row = await client.from('profiles').select('is_admin').eq('id', uid).maybeSingle();
      _set((row?['is_admin'] as bool?) ?? false);
    } catch (_) {
      _set(false); // fail closed: treat as a normal user
    }
  }

  /// Clears the cached status (on sign-out).
  void reset() => _set(null);

  void _set(bool? value) {
    if (_isAdmin != value) {
      _isAdmin = value;
      notifyListeners();
    }
  }
}
