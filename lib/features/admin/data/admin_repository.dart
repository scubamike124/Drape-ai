import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_models.dart';

/// Reads admin-only data from Supabase. The `admin_dashboard` RPC enforces the
/// admin check server-side (SECURITY DEFINER), so a non-admin call throws.
class AdminRepository {
  SupabaseClient get _client => Supabase.instance.client;

  /// True if the signed-in user has the `is_admin` flag on their profile.
  Future<bool> isCurrentUserAdmin() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return false;
    final row = await _client.from('profiles').select('is_admin').eq('id', uid).maybeSingle();
    return (row?['is_admin'] as bool?) ?? false;
  }

  /// Loads the full dashboard payload (totals + per-user metrics).
  Future<AdminDashboard> load() async {
    final res = await _client.rpc('admin_dashboard');
    return AdminDashboard.fromJson((res as Map).cast<String, dynamic>());
  }
}
