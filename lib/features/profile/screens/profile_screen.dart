import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/models/user_profile.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileControllerProvider);

    return Scaffold(
      body: AsyncValueView(
        value: profileAsync,
        data: (profile) => _ProfileBody(profile: profile),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(profileControllerProvider.notifier);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Spacing.gutter, Spacing.lg, Spacing.gutter, Spacing.xxl),
          children: [
        Text('Profile', style: context.text.displaySmall),
        const SizedBox(height: Spacing.lg),
        Row(
          children: [
            ClipOval(
              child: SizedBox(
                width: 72,
                height: 72,
                child: profile.avatarUrl != null
                    ? NetworkPhoto(url: profile.avatarUrl!)
                    : const ColoredBox(color: DrapeColors.linen),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.displayName, style: context.text.headlineSmall),
                  Text('@${profile.handle}', style: context.text.bodyMedium),
                ],
              ),
            ),
            if (!profile.isPro)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: DrapeColors.clayWash,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('Free', style: context.text.labelSmall!.copyWith(color: DrapeColors.clay)),
              ),
          ],
        ),
        if (profile.bio.isNotEmpty) ...[
          const SizedBox(height: Spacing.md),
          Text(profile.bio, style: context.text.bodyLarge),
        ],
        const SizedBox(height: Spacing.xl),
        OutlinedButton.icon(
          onPressed: () => context.showSnack('Editing comes with the backend.'),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit profile'),
        ),
        const SizedBox(height: Spacing.xl),
        _ToggleTile(
          title: 'Public profile',
          subtitle: 'Let others find you at /u/${profile.handle}',
          value: profile.isPublic,
          onChanged: controller.setPublic,
        ),
        const Divider(),
        _ToggleTile(
          title: 'Creator program',
          subtitle: 'Share looks publicly and grow a following',
          value: profile.isCreator,
          onChanged: controller.setCreator,
        ),
        const SizedBox(height: Spacing.xl),
        _ReferralCard(profile: profile),
        const SizedBox(height: Spacing.xl),
        _NavTile(
          icon: Icons.luggage_outlined,
          label: 'Trips & planning',
          onTap: () => context.push(Routes.planPath),
        ),
        _NavTile(
          icon: Icons.favorite_border,
          label: 'Saved finds',
          onTap: () => context.push(Routes.wishlistPath),
        ),
        _NavTile(
          icon: Icons.shopping_bag_outlined,
          label: 'Shop recommendations',
          onTap: () => context.push(Routes.shopPath),
        ),
        _NavTile(
          icon: Icons.settings_outlined,
          label: 'Settings',
          onTap: () => context.push(Routes.settingsPath),
        ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: DrapeColors.clay,
      value: value,
      onChanged: onChanged,
      title: Text(title, style: context.text.titleMedium),
      subtitle: Text(subtitle, style: context.text.bodySmall),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: DrapeColors.linen,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: DrapeColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Refer friends, earn Pro', style: context.text.titleLarge),
          const SizedBox(height: Spacing.xs),
          Text('3 friends = 1 month of Pro, on us.', style: context.text.bodyMedium),
          const SizedBox(height: Spacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: profile.referralsCompleted / 3,
              minHeight: 8,
              backgroundColor: DrapeColors.paper,
              color: DrapeColors.clay,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Text('${profile.referralsCompleted} of 3 friends joined', style: context.text.bodySmall),
          const SizedBox(height: Spacing.md),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                  decoration: BoxDecoration(
                    color: DrapeColors.paper,
                    borderRadius: BorderRadius.circular(Radii.sm),
                    border: Border.all(color: DrapeColors.line),
                  ),
                  child: Text(profile.referralCode, style: context.text.titleSmall),
                ),
              ),
              const SizedBox(width: Spacing.sm),
              TextButton(
                onPressed: () => context.showSnack('Invite link copied (mock).'),
                child: const Text('Share'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: DrapeColors.ink),
      title: Text(label, style: context.text.titleMedium),
      trailing: const Icon(Icons.chevron_right, color: DrapeColors.mist),
      onTap: onTap,
    );
  }
}
