// Data shapes for the admin dashboard, parsed from the `admin_dashboard` RPC.

class AdminDashboard {
  const AdminDashboard({
    required this.totals,
    required this.freeScanLimit,
    required this.freeTryonLimit,
    required this.users,
  });

  final AdminTotals totals;
  final int freeScanLimit;
  final int freeTryonLimit;
  final List<AdminUser> users;

  factory AdminDashboard.fromJson(Map<String, dynamic> j) {
    final limits = (j['free_limits'] as Map?) ?? const {};
    return AdminDashboard(
      totals: AdminTotals.fromJson((j['totals'] as Map?)?.cast<String, dynamic>() ?? const {}),
      freeScanLimit: (limits['scans'] as num?)?.toInt() ?? 3,
      freeTryonLimit: (limits['tryons'] as num?)?.toInt() ?? 3,
      users: ((j['users'] as List?) ?? const [])
          .map((e) => AdminUser.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}

class AdminTotals {
  const AdminTotals({
    required this.users,
    required this.proUsers,
    required this.totalRequests,
    required this.totalEarnings,
  });

  final int users;
  final int proUsers;
  final int totalRequests;
  final double totalEarnings;

  factory AdminTotals.fromJson(Map<String, dynamic> j) => AdminTotals(
        users: (j['users'] as num?)?.toInt() ?? 0,
        proUsers: (j['pro_users'] as num?)?.toInt() ?? 0,
        totalRequests: (j['total_requests'] as num?)?.toInt() ?? 0,
        totalEarnings: (j['total_earnings'] as num?)?.toDouble() ?? 0,
      );
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.name,
    required this.isPro,
    required this.isAdmin,
    required this.planExpiry,
    required this.createdAt,
    required this.scans,
    required this.tryons,
    required this.plan,
    required this.revenue,
  });

  final String id;
  final String email;
  final String name;
  final bool isPro;
  final bool isAdmin;
  final DateTime? planExpiry;
  final DateTime? createdAt;
  final int scans;
  final int tryons;
  final String? plan; // 'monthly' | 'annual' | null
  final double revenue;

  int get totalRequests => scans + tryons;

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        id: j['id'] as String,
        email: (j['email'] as String?) ?? '—',
        name: (j['name'] as String?)?.trim().isNotEmpty == true ? j['name'] as String : '—',
        isPro: (j['is_pro'] as bool?) ?? false,
        isAdmin: (j['is_admin'] as bool?) ?? false,
        planExpiry: _date(j['plan_expiry']),
        createdAt: _date(j['created_at']),
        scans: (j['scans'] as num?)?.toInt() ?? 0,
        tryons: (j['tryons'] as num?)?.toInt() ?? 0,
        plan: j['plan'] as String?,
        revenue: (j['revenue'] as num?)?.toDouble() ?? 0,
      );

  static DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
}
