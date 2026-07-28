import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/supabase/auth_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../admin/providers/admin_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
        children: [
          if (isAdmin)
            _SettingsSection(title: 'Admin', tiles: [
              _SettingsTile(
                icon: Icons.admin_panel_settings_outlined,
                label: 'Admin panel',
                onTap: () => context.push(Routes.admin),
              ),
            ]),
          _SettingsSection(title: 'Account', tiles: [
            _SettingsTile(
              icon: Icons.person_outline,
              label: 'Edit profile',
              onTap: () => context.push(Routes.editProfilePath),
            ),
            _SettingsTile(icon: Icons.workspace_premium_outlined, label: 'Subscription', trailing: 'Free'),
            _SettingsTile(icon: Icons.notifications_outlined, label: 'Notifications'),
          ]),
          _SettingsSection(title: 'Vera', tiles: [
            _SettingsTile(
              icon: Icons.auto_awesome_outlined,
              label: 'Replay Vera’s setup',
              onTap: () => context.push(Routes.onboarding),
            ),
            _SettingsTile(icon: Icons.tune, label: 'Style preferences'),
            _SettingsTile(icon: Icons.straighten_outlined, label: 'Sizes'),
          ]),
          _SettingsSection(title: 'About', tiles: [
            _SettingsTile(
              icon: Icons.lock_outline,
              label: 'Privacy policy',
              onTap: () => context.push(Routes.privacy),
            ),
            _SettingsTile(
              icon: Icons.description_outlined,
              label: 'Terms & conditions',
              onTap: () => context.push(Routes.terms),
            ),
            _SettingsTile(
              icon: Icons.gavel_outlined,
              label: 'Disclaimer',
              onTap: () => context.push(Routes.disclaimer),
            ),
            _SettingsTile(
              icon: Icons.support_agent_outlined,
              label: 'Contact & support',
              onTap: () => context.push(Routes.contact),
            ),
          ]),
          const SizedBox(height: Spacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter),
            child: Column(
              children: [
                OutlinedButton(
                  onPressed: () async {
                    await AuthRepository.instance.signOut();
                    if (context.mounted) context.go(Routes.auth);
                  },
                  child: const Text('Sign out'),
                ),
                const SizedBox(height: Spacing.md),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DrapeColors.error,
                    side: const BorderSide(color: DrapeColors.error),
                  ),
                  onPressed: () => context.showSnack('Account deletion lands with the backend.'),
                  child: const Text('Delete account'),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Center(child: Text('Drape v1.0.0', style: context.text.bodySmall)),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.sm),
          child: Text(title.toUpperCase(), style: context.text.labelSmall),
        ),
        ...tiles,
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.icon, required this.label, this.trailing, this.onTap});

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: DrapeColors.ink),
      title: Text(label, style: context.text.titleMedium),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(trailing!, style: context.text.bodyMedium),
          const SizedBox(width: Spacing.xs),
          const Icon(Icons.chevron_right, color: DrapeColors.mist),
        ],
      ),
      onTap: onTap ?? () => context.showSnack('“$label” is part of a later phase.'),
    );
  }
}
