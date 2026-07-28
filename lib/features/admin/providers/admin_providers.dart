import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/admin_models.dart';
import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) => AdminRepository());

/// Whether the current user may see the admin panel (gates the Settings entry).
final isAdminProvider = FutureProvider<bool>((ref) {
  return ref.watch(adminRepositoryProvider).isCurrentUserAdmin();
});

/// The admin dashboard payload (users, totals, earnings).
final adminDashboardProvider = FutureProvider<AdminDashboard>((ref) {
  return ref.watch(adminRepositoryProvider).load();
});
