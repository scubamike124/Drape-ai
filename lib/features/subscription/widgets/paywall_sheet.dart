import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/subscription_provider.dart';

/// Shows the Drape Pro paywall. Returns true if the user subscribed.
Future<bool> showPaywall(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: DrapeColors.espresso.withValues(alpha: 0.55),
    builder: (_) => const PaywallSheet(),
  );
  return result ?? false;
}

class PaywallSheet extends ConsumerStatefulWidget {
  const PaywallSheet({super.key});

  @override
  ConsumerState<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends ConsumerState<PaywallSheet> {
  BillingPlan _plan = BillingPlan.annual;
  bool _busy = false;

  static const _features = [
    'Unlimited AI try-ons',
    'Save & revisit every look forever',
    'Priority AI — 2× faster renders',
    'Cancel anytime in Settings',
  ];

  Future<void> _startTrial() async {
    setState(() => _busy = true);
    await ref.read(subscriptionProvider.notifier).subscribe(_plan);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    context.showSnack('You’re on Drape Pro ✨ — enjoy your free trial.');
  }

  void _restore() {
    final has = ref.read(subscriptionProvider.notifier).restore();
    context.showSnack(has ? 'Purchases restored.' : 'No purchases to restore.');
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 560;
    return Dialog(
      backgroundColor: DrapeColors.paper,
      insetPadding: EdgeInsets.symmetric(horizontal: wide ? 40 : 12, vertical: Spacing.lg),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(wide ? Spacing.xl : Spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: _busy ? null : () => Navigator.of(context).pop(false),
                  child: const Icon(Icons.close, color: DrapeColors.slate),
                ),
              ),
              Text('Don’t lose your looks',
                  style: DrapeTypography.serif(size: 30, weight: FontWeight.w600, height: 1.1)),
              const SizedBox(height: Spacing.sm),
              Text('Vera’s done for today. Want her on call?',
                  style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
              const SizedBox(height: Spacing.sm),
              Text(
                'Keep your saved looks, unlock unlimited try-ons, and never see this screen again. '
                'Start a 3-day free trial — cancel anytime before it ends and pay nothing.',
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: Spacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _PlanCard(
                      title: 'Annual',
                      subtitle: '3 days free, then \$59.99/yr',
                      badge: 'Save 40%',
                      selected: _plan == BillingPlan.annual,
                      onTap: () => setState(() => _plan = BillingPlan.annual),
                    ),
                  ),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: _PlanCard(
                      title: 'Monthly',
                      subtitle: 'Billed every month · \$7.99',
                      selected: _plan == BillingPlan.monthly,
                      onTap: () => setState(() => _plan = BillingPlan.monthly),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.lg),
              ..._features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.sm),
                  child: Row(
                    children: [
                      const Text('→ ', style: TextStyle(color: DrapeColors.clay, fontWeight: FontWeight.w700)),
                      Expanded(child: Text(f, style: context.text.bodyLarge!.copyWith(color: DrapeColors.ink))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: DrapeColors.espresso),
                onPressed: _busy ? null : _startTrial,
                child: _busy
                    ? const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.onEspresso))
                    : const Text('Start 3-day free trial'),
              ),
              const SizedBox(height: Spacing.sm),
              TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(foregroundColor: DrapeColors.slate),
                child: const Text('Not now — I’ll lose my looks'),
              ),
              TextButton(
                onPressed: _busy ? null : _restore,
                child: const Text('Restore purchases'),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                'Billed through your Google Play account. Manage or cancel anytime in your device settings.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: selected ? DrapeColors.clayWash : DrapeColors.linen,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: selected ? DrapeColors.clay : DrapeColors.line, width: selected ? 1.6 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
                const Spacer(),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: DrapeColors.clay, borderRadius: BorderRadius.circular(999)),
                    child: Text(badge!, style: DrapeTypography.sans(size: 10, weight: FontWeight.w700, color: DrapeColors.white)),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
