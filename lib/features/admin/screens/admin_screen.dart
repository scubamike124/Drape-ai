import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/supabase/auth_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_value_view.dart';
import '../data/admin_models.dart';
import '../providers/admin_providers.dart';

/// The admin console: a sidebar-shell dashboard (Dashboard / Users /
/// Subscriptions) over the `admin_dashboard` RPC data. Admins are routed here
/// exclusively; the RPC also enforces the is_admin check server-side.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

enum _Nav { dashboard, users, subscriptions }

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  _Nav _nav = _Nav.dashboard;
  String _query = '';

  String get _title => switch (_nav) {
        _Nav.dashboard => 'Dashboard',
        _Nav.users => 'Users',
        _Nav.subscriptions => 'Subscriptions',
      };

  Future<void> _signOut() => AuthRepository.instance.signOut();

  String get _adminEmail => Supabase.instance.client.auth.currentUser?.email ?? '';

  String get _adminName {
    final meta = Supabase.instance.client.auth.currentUser?.userMetadata?['name'];
    if (meta is String && meta.trim().isNotEmpty) return meta.trim();
    final email = _adminEmail;
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : (email.isEmpty ? 'Admin' : email);
  }

  void _select(_Nav n, {required bool wide}) {
    setState(() => _nav = n);
    if (!wide) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminDashboardProvider);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    final sidebar = _Sidebar(
      active: _nav,
      onSelect: (n) => _select(n, wide: wide),
      onSignOut: _signOut,
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: DrapeColors.paper,
      drawer: wide ? null : Drawer(backgroundColor: DrapeColors.espresso, child: sidebar),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide) SizedBox(width: 248, child: sidebar),
            Expanded(
              child: Column(
                children: [
                  _TopBar(
                    wide: wide,
                    title: _title,
                    adminName: _adminName,
                    adminEmail: _adminEmail,
                    onMenu: () => _scaffoldKey.currentState?.openDrawer(),
                    onRefresh: () => ref.invalidate(adminDashboardProvider),
                    onSignOut: _signOut,
                  ),
                  Expanded(
                    child: AsyncValueView(
                      value: async,
                      onRetry: () => ref.invalidate(adminDashboardProvider),
                      data: (d) => RefreshIndicator(
                        color: DrapeColors.clay,
                        onRefresh: () => ref.refresh(adminDashboardProvider.future),
                        child: switch (_nav) {
                          _Nav.dashboard => _DashboardView(data: d, wide: wide),
                          _Nav.users => _UsersView(
                              data: d,
                              query: _query,
                              onQuery: (q) => setState(() => _query = q),
                            ),
                          _Nav.subscriptions => _SubscriptionsView(data: d),
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sidebar ─────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.active, required this.onSelect, required this.onSignOut});

  final _Nav active;
  final ValueChanged<_Nav> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DrapeColors.espresso,
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg, horizontal: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.sm, Spacing.xs, 0, Spacing.lg),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: const BoxDecoration(color: DrapeColors.clay, shape: BoxShape.circle),
                ),
                Text('Drape',
                    style: DrapeTypography.serifItalic(
                        size: 22, weight: FontWeight.w600, color: DrapeColors.onEspresso)),
                const SizedBox(width: 6),
                Text('Admin',
                    style: DrapeTypography.sans(
                        size: 13, weight: FontWeight.w600, color: DrapeColors.clay)),
              ],
            ),
          ),
          _NavTile(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            selected: active == _Nav.dashboard,
            onTap: () => onSelect(_Nav.dashboard),
          ),
          _NavTile(
            icon: Icons.people_alt_outlined,
            label: 'Users',
            selected: active == _Nav.users,
            onTap: () => onSelect(_Nav.users),
          ),
          _NavTile(
            icon: Icons.workspace_premium_outlined,
            label: 'Subscriptions',
            selected: active == _Nav.subscriptions,
            onTap: () => onSelect(_Nav.subscriptions),
          ),
          const Spacer(),
          const Divider(color: Color(0x22F3EBDC), height: 1),
          const SizedBox(height: Spacing.sm),
          _NavTile(
            icon: Icons.logout,
            label: 'Sign out',
            selected: false,
            onTap: onSignOut,
          ),
          const SizedBox(height: Spacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: Spacing.sm),
            child: Text('© 2026 Drape',
                style: DrapeTypography.sans(size: 11, color: const Color(0x80F3EBDC))),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? DrapeColors.onEspresso : const Color(0xFFB8AD9D);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? DrapeColors.clay : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: selected ? DrapeColors.white : color),
                const SizedBox(width: Spacing.sm),
                Text(label,
                    style: DrapeTypography.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: selected ? DrapeColors.white : color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Top bar ───────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.wide,
    required this.title,
    required this.adminName,
    required this.adminEmail,
    required this.onMenu,
    required this.onRefresh,
    required this.onSignOut,
  });

  final bool wide;
  final String title;
  final String adminName;
  final String adminEmail;
  final VoidCallback onMenu;
  final VoidCallback onRefresh;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(wide ? Spacing.xl : Spacing.md, Spacing.md, wide ? Spacing.xl : Spacing.md, Spacing.md),
      decoration: const BoxDecoration(
        color: DrapeColors.paper,
        border: Border(bottom: BorderSide(color: DrapeColors.line)),
      ),
      child: Row(
        children: [
          if (!wide)
            IconButton(
              icon: const Icon(Icons.menu, color: DrapeColors.ink),
              onPressed: onMenu,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: DrapeTypography.serif(size: wide ? 24 : 20, weight: FontWeight.w600)),
                if (wide)
                  Text('Welcome back — here’s how Drape is doing.', style: context.text.bodySmall),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: DrapeColors.slate),
            tooltip: 'Refresh',
            onPressed: onRefresh,
          ),
          const SizedBox(width: Spacing.xs),
          _AdminMenu(name: adminName, email: adminEmail, showName: wide, onSignOut: onSignOut),
        ],
      ),
    );
  }
}

/// The admin avatar in the top bar: initials in a coral circle that opens a
/// menu with the admin's name/email and a Sign out action.
class _AdminMenu extends StatelessWidget {
  const _AdminMenu({required this.name, required this.email, required this.showName, required this.onSignOut});

  final String name;
  final String email;
  final bool showName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'A';
    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      color: DrapeColors.white,
      onSelected: (v) {
        if (v == 'signout') onSignOut();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
              Text(email, style: context.text.bodySmall),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'signout',
          child: Row(
            children: [
              const Icon(Icons.logout, size: 18, color: DrapeColors.ink),
              const SizedBox(width: Spacing.sm),
              Text('Sign out', style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
            ],
          ),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: DrapeColors.clay,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: DrapeColors.clay.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3)),
              ],
            ),
            child: Text(initial,
                style: DrapeTypography.sans(size: 16, weight: FontWeight.w700, color: DrapeColors.white)),
          ),
          if (showName) ...[
            const SizedBox(width: Spacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DrapeTypography.sans(size: 13, weight: FontWeight.w600, color: DrapeColors.ink)),
                  Text('Admin', style: DrapeTypography.sans(size: 11, color: DrapeColors.slate)),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: DrapeColors.slate),
          ],
        ],
      ),
    );
  }
}

// ── Dashboard view ───────────────────────────────────────────────────────────

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.data, required this.wide});

  final AdminDashboard data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = data.totals;
    final totalScans = data.users.fold<int>(0, (s, u) => s + u.scans);
    final totalTryons = data.users.fold<int>(0, (s, u) => s + u.tryons);
    final freeUsers = (t.users - t.proUsers).clamp(0, t.users);

    final pad = wide ? Spacing.xl : Spacing.gutter;
    return ListView(
      padding: EdgeInsets.fromLTRB(pad, Spacing.lg, pad, Spacing.xxl),
      children: [
        // Stat cards
        _CardsWrap(
          wide: wide,
          children: [
            _StatCard(label: 'Total users', value: '${t.users}', icon: Icons.people_alt_outlined, tint: const Color(0xFF6C8AE4)),
            _StatCard(label: 'Pro subscribers', value: '${t.proUsers}', icon: Icons.workspace_premium_outlined, tint: DrapeColors.clay),
            _StatCard(label: 'AI requests', value: '${t.totalRequests}', icon: Icons.bolt_outlined, tint: const Color(0xFF59A989)),
            _StatCard(label: 'Earnings', value: '\$${t.totalEarnings.toStringAsFixed(2)}', icon: Icons.payments_outlined, tint: DrapeColors.ink, highlight: true),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        // Chart + plan breakdown
        _ResponsiveRow(
          wide: wide,
          leftFlex: 2,
          rightFlex: 1,
          left: _Panel(
            title: 'AI requests by user',
            subtitle: 'Scans + try-ons · this month',
            child: _RequestsChart(users: data.users),
          ),
          right: _Panel(
            title: 'Plan breakdown',
            child: _PlanBreakdown(
              free: freeUsers,
              pro: t.proUsers,
              scans: totalScans,
              tryons: totalTryons,
            ),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        // Recent users
        _Panel(
          title: 'Recent users',
          child: _UserTable(
            users: _recent(data.users),
            scanLimit: data.freeScanLimit,
            tryonLimit: data.freeTryonLimit,
          ),
        ),
      ],
    );
  }

  List<AdminUser> _recent(List<AdminUser> users) {
    final sorted = [...users]..sort((a, b) {
        final ad = a.createdAt, bd = b.createdAt;
        if (ad == null && bd == null) return 0;
        if (ad == null) return 1;
        if (bd == null) return -1;
        return bd.compareTo(ad);
      });
    return sorted.take(6).toList();
  }
}

// ── Users view ───────────────────────────────────────────────────────────────

class _UsersView extends StatelessWidget {
  const _UsersView({required this.data, required this.query, required this.onQuery});

  final AdminDashboard data;
  final String query;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? Spacing.xl : Spacing.gutter;
    final q = query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? data.users
        : data.users.where((u) => u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q)).toList();

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, Spacing.lg, pad, Spacing.xxl),
      children: [
        TextField(
          onChanged: onQuery,
          decoration: InputDecoration(
            hintText: 'Search users by name or email…',
            prefixIcon: const Icon(Icons.search, color: DrapeColors.mist),
            filled: true,
            fillColor: DrapeColors.linen,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.md), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: Spacing.md),
        _Panel(
          title: '${filtered.length} ${filtered.length == 1 ? 'user' : 'users'}',
          child: filtered.isEmpty
              ? _EmptyNote('No users match “$query”.')
              : _UserTable(users: filtered, scanLimit: data.freeScanLimit, tryonLimit: data.freeTryonLimit),
        ),
      ],
    );
  }
}

// ── Subscriptions view ───────────────────────────────────────────────────────

class _SubscriptionsView extends StatelessWidget {
  const _SubscriptionsView({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? Spacing.xl : Spacing.gutter;
    final subs = data.users.where((u) => u.isPro || u.revenue > 0).toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, Spacing.lg, pad, Spacing.xxl),
      children: [
        _CardsWrap(
          wide: wide,
          children: [
            _StatCard(label: 'Total earnings', value: '\$${data.totals.totalEarnings.toStringAsFixed(2)}', icon: Icons.payments_outlined, tint: DrapeColors.ink, highlight: true),
            _StatCard(label: 'Pro subscribers', value: '${data.totals.proUsers}', icon: Icons.workspace_premium_outlined, tint: DrapeColors.clay),
          ],
        ),
        const SizedBox(height: Spacing.lg),
        _Panel(
          title: 'Subscribers',
          child: subs.isEmpty
              ? _EmptyNote('No subscriptions yet. Earnings appear here once a user upgrades to Pro.')
              : Column(
                  children: [
                    for (final u in subs) _SubscriberRow(user: u),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SubscriberRow extends StatelessWidget {
  const _SubscriberRow({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        children: [
          _Avatar(name: user.name),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, overflow: TextOverflow.ellipsis, style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
                Text(user.email, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
              ],
            ),
          ),
          _PlanBadge(user: user),
          const SizedBox(width: Spacing.md),
          Text('\$${user.revenue.toStringAsFixed(2)}',
              style: context.text.titleMedium!.copyWith(color: DrapeColors.clay, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ── Shared building blocks ───────────────────────────────────────────────────

/// Lays out stat cards: a 4/2-up grid that wraps responsively.
class _CardsWrap extends StatelessWidget {
  const _CardsWrap({required this.children, required this.wide});

  final List<Widget> children;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = wide ? math.min(children.length, 4) : 2;
      const gap = Spacing.md;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.tint, this.highlight = false});

  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: highlight ? DrapeColors.espresso : DrapeColors.white,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: highlight ? DrapeColors.espresso : DrapeColors.line),
        boxShadow: [
          BoxShadow(color: DrapeColors.ink.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: highlight ? DrapeColors.clay.withValues(alpha: 0.25) : tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Icon(icon, size: 20, color: highlight ? DrapeColors.clay : tint),
          ),
          const SizedBox(height: Spacing.md),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DrapeTypography.serif(size: 26, weight: FontWeight.w600, height: 1.0)
                  .copyWith(color: highlight ? DrapeColors.onEspresso : DrapeColors.ink)),
          const SizedBox(height: 3),
          Text(label,
              style: DrapeTypography.sans(
                  size: 12, weight: FontWeight.w500, color: highlight ? const Color(0xFFB8AD9D) : DrapeColors.slate)),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: DrapeColors.white,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
        boxShadow: [
          BoxShadow(color: DrapeColors.ink.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: context.text.bodySmall),
          ],
          const SizedBox(height: Spacing.lg),
          child,
        ],
      ),
    );
  }
}

/// Two panels side-by-side on wide screens, stacked on narrow.
class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({
    required this.wide,
    required this.left,
    required this.right,
    this.leftFlex = 1,
    this.rightFlex = 1,
  });

  final bool wide;
  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return Column(children: [left, const SizedBox(height: Spacing.lg), right]);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: leftFlex, child: left),
          const SizedBox(width: Spacing.lg),
          Expanded(flex: rightFlex, child: right),
        ],
      ),
    );
  }
}

/// Vertical bar chart of the top users by AI requests. Pure-Flutter, no deps.
class _RequestsChart extends StatelessWidget {
  const _RequestsChart({required this.users});

  final List<AdminUser> users;

  @override
  Widget build(BuildContext context) {
    final top = [...users.where((u) => u.totalRequests > 0)]
      ..sort((a, b) => b.totalRequests.compareTo(a.totalRequests));
    final data = top.take(6).toList();
    if (data.isEmpty) return const _EmptyNote('No AI requests yet.');
    final maxV = data.map((u) => u.totalRequests).reduce(math.max);

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final u in data)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  children: [
                    Text('${u.totalRequests}',
                        style: DrapeTypography.sans(size: 12, weight: FontWeight.w700, color: DrapeColors.ink)),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: (u.totalRequests / maxV).clamp(0.04, 1.0),
                          widthFactor: 0.7,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [DrapeColors.clay, Color(0xFFE7A38F)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _firstName(u.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanBreakdown extends StatelessWidget {
  const _PlanBreakdown({required this.free, required this.pro, required this.scans, required this.tryons});

  final int free;
  final int pro;
  final int scans;
  final int tryons;

  @override
  Widget build(BuildContext context) {
    final total = (free + pro).clamp(1, 1 << 30);
    final proPct = pro / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Proportion bar
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                Expanded(flex: math.max(pro, 0) == 0 ? 0 : pro, child: const ColoredBox(color: DrapeColors.clay)),
                Expanded(flex: math.max(free, 0) == 0 ? 1 : free, child: const ColoredBox(color: DrapeColors.line)),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        _Legend(color: DrapeColors.clay, label: 'Pro', value: '$pro (${(proPct * 100).toStringAsFixed(0)}%)'),
        const SizedBox(height: Spacing.sm),
        _Legend(color: DrapeColors.line, label: 'Free', value: '$free'),
        const Divider(height: Spacing.xl, color: DrapeColors.line),
        _Legend(color: const Color(0xFF59A989), label: 'Total scans', value: '$scans'),
        const SizedBox(height: Spacing.sm),
        _Legend(color: const Color(0xFF6C8AE4), label: 'Total try-ons', value: '$tryons'),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: Spacing.sm),
        Text(label, style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink)),
        const Spacer(),
        Text(value, style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

/// A list-style table of users with avatar, plan, usage and revenue.
class _UserTable extends StatelessWidget {
  const _UserTable({required this.users, required this.scanLimit, required this.tryonLimit});

  final List<AdminUser> users;
  final int scanLimit;
  final int tryonLimit;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const _EmptyNote('No users yet.');
    return Column(
      children: [
        for (var i = 0; i < users.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: DrapeColors.line),
          _UserRow(user: users[i], scanLimit: scanLimit, tryonLimit: tryonLimit),
        ],
      ],
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.user, required this.scanLimit, required this.tryonLimit});

  final AdminUser user;
  final int scanLimit;
  final int tryonLimit;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      child: Row(
        children: [
          _Avatar(name: user.name),
          const SizedBox(width: Spacing.md),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(user.name,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
                    ),
                    if (user.isAdmin) ...[
                      const SizedBox(width: 6),
                      const _MiniTag('ADMIN', DrapeColors.ink),
                    ],
                  ],
                ),
                Text(user.email, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
              ],
            ),
          ),
          if (wide) ...[
            Expanded(
              flex: 2,
              child: Text('${user.scans}/${user.isPro ? '∞' : scanLimit} scans · ${user.tryons}/${user.isPro ? '∞' : tryonLimit} tries',
                  textAlign: TextAlign.center, style: context.text.bodySmall),
            ),
            Expanded(
              flex: 1,
              child: Text('${user.totalRequests}',
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink, fontWeight: FontWeight.w700)),
            ),
          ],
          const SizedBox(width: Spacing.sm),
          _PlanBadge(user: user),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty && name.trim() != '—' ? name.trim()[0].toUpperCase() : '?';
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: DrapeColors.clayWash, shape: BoxShape.circle),
      child: Text(initial, style: DrapeTypography.serif(size: 18, weight: FontWeight.w600, color: DrapeColors.clay)),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    if (!user.isPro) return const _MiniTag('FREE', DrapeColors.slate);
    final label = switch (user.plan) {
      'annual' => 'PRO · ANNUAL',
      'monthly' => 'PRO · MONTHLY',
      _ => 'PRO',
    };
    return _MiniTag(label, DrapeColors.clay);
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: DrapeTypography.sans(size: 10, weight: FontWeight.w700, color: DrapeColors.white)),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      child: Center(child: Text(message, textAlign: TextAlign.center, style: context.text.bodyMedium)),
    );
  }
}

String _firstName(String name) {
  final n = name.trim();
  if (n.isEmpty || n == '—') return '—';
  return n.split(RegExp(r'\s+')).first;
}
