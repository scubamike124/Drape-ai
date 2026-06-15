import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../closet/providers/closet_providers.dart';
import '../../subscription/providers/subscription_provider.dart';
import '../../subscription/widgets/paywall_sheet.dart';
import '../providers/today_mode_provider.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _occasion = TextEditingController();
  final _weather = TextEditingController();

  static const _challenge = ('High-low', 'Pair your most polished piece with your most casual');

  @override
  void dispose() {
    _occasion.dispose();
    _weather.dispose();
    super.dispose();
  }

  Future<void> _style(BuildContext context) async {
    final isPro = ref.read(subscriptionProvider).isPro;
    if (!isPro) {
      final subscribed = await showPaywall(context);
      if (!subscribed || !context.mounted) return;
    }
    // Pro (or just subscribed): hand off to the styling results.
    context.push(Routes.styleMePath);
  }

  @override
  Widget build(BuildContext context) {
    final fatigue = ref.watch(decisionFatigueProvider);
    final count = ref.watch(closetItemsProvider).value?.length ?? 0;
    final canStyle = count >= 2;
    final wide = MediaQuery.sizeOf(context).width > 720;

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.gutter, Spacing.xl, Spacing.gutter, Spacing.xxl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('TODAY · WITH VERA', style: DrapeTypography.eyebrow())),
                    const _StreakBadge(),
                  ],
                ),
                const SizedBox(height: Spacing.md),
                _Headline(fatigue: fatigue, wide: wide),
                const SizedBox(height: Spacing.sm),
                Text(
                  fatigue
                      ? '“I already know your closet. I picked one. Done.” — Vera'
                      : '“Tell me where you’re going. I’ll pull the look.” — Vera, your stylist',
                  style: context.text.bodyLarge!.copyWith(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: Spacing.xl),
                _FatigueToggle(
                  value: fatigue,
                  onChanged: (v) => ref.read(decisionFatigueProvider.notifier).set(v),
                ),
                const SizedBox(height: Spacing.lg),
                if (fatigue)
                  _FatigueMode(enabled: canStyle, onPick: () => _style(context))
                else
                  _FormMode(
                    occasion: _occasion,
                    weather: _weather,
                    enabled: canStyle,
                    challenge: _challenge,
                    onUseChallenge: () => setState(() => _occasion.text = _challenge.$2),
                    onUseLocation: () => setState(() => _weather.text = '62°F, light drizzle'),
                    onStyle: () => _style(context),
                  ),
                if (!canStyle) ...[
                  const SizedBox(height: Spacing.xl),
                  _NeedItemsBanner(onGoToCloset: () => context.go(Routes.closet)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.fatigue, required this.wide});

  final bool fatigue;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final size = wide ? 52.0 : 38.0;
    final roman = DrapeTypography.serif(size: size, weight: FontWeight.w600, height: 1.05);
    final italic = DrapeTypography.serifItalic(size: size, weight: FontWeight.w600, color: DrapeColors.ink, height: 1.05);
    return Text.rich(
      fatigue
          ? TextSpan(children: [
              TextSpan(text: 'No thinking. ', style: roman),
              TextSpan(text: 'Just wear this.', style: italic),
            ])
          : TextSpan(children: [
              TextSpan(text: 'What’s the ', style: roman),
              TextSpan(text: 'occasion?', style: italic),
            ]),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: DrapeColors.clayWash,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: DrapeColors.clay.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥 ', style: TextStyle(fontSize: 12)),
          Text('1-DAY STREAK', style: DrapeTypography.eyebrow()),
        ],
      ),
    );
  }
}

class _FatigueToggle extends StatelessWidget {
  const _FatigueToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DECISION FATIGUE MODE', style: DrapeTypography.eyebrow()),
                const SizedBox(height: 4),
                Text(
                  value
                      ? 'One outfit a day, auto-picked from your DNA. No prompts.'
                      : 'Skip the form. Let Vera pick one for you each morning.',
                  style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: Spacing.md),
          Switch.adaptive(value: value, onChanged: onChanged, activeThumbColor: DrapeColors.clay),
        ],
      ),
    );
  }
}

class _FatigueMode extends StatelessWidget {
  const _FatigueMode({required this.enabled, required this.onPick});

  final bool enabled;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: DrapeColors.espresso,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 36),
            ),
            onPressed: enabled ? onPick : null,
            child: const Text('Pick my outfit'),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text('WANT TO OVERRIDE? TURN OFF DECISION FATIGUE MODE ABOVE.',
            style: DrapeTypography.eyebrow(color: DrapeColors.mist)),
      ],
    );
  }
}

class _FormMode extends StatelessWidget {
  const _FormMode({
    required this.occasion,
    required this.weather,
    required this.enabled,
    required this.challenge,
    required this.onUseChallenge,
    required this.onUseLocation,
    required this.onStyle,
  });

  final TextEditingController occasion;
  final TextEditingController weather;
  final bool enabled;
  final (String, String) challenge;
  final VoidCallback onUseChallenge;
  final VoidCallback onUseLocation;
  final VoidCallback onStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('TODAY’S CHALLENGE', style: DrapeTypography.eyebrow())),
                  GestureDetector(
                    onTap: onUseChallenge,
                    child: Text('USE AS OCCASION →', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              Text(challenge.$1,
                  style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink)),
              const SizedBox(height: 4),
              Text(challenge.$2, style: context.text.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        _Card(
          child: Row(
            children: [
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: 'WEATHER  ', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
                  TextSpan(text: 'Unknown — share location for smarter picks', style: context.text.bodyMedium),
                ])),
              ),
              const SizedBox(width: Spacing.md),
              OutlinedButton(
                onPressed: onUseLocation,
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                child: const Text('USE MY LOCATION'),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Text('OCCASION', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
        const SizedBox(height: Spacing.sm),
        TextField(controller: occasion, decoration: const InputDecoration(hintText: 'e.g. Dinner date, Office Monday…')),
        const SizedBox(height: Spacing.lg),
        Text('OVERRIDE WEATHER (OPTIONAL)', style: DrapeTypography.eyebrow(color: DrapeColors.slate)),
        const SizedBox(height: Spacing.sm),
        TextField(controller: weather, decoration: const InputDecoration(hintText: '62°F, light drizzle')),
        const SizedBox(height: Spacing.lg),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: DrapeColors.espresso,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 36),
            ),
            onPressed: enabled ? onStyle : null,
            child: const Text('Style me'),
          ),
        ),
      ],
    );
  }
}

class _NeedItemsBanner extends StatelessWidget {
  const _NeedItemsBanner({required this.onGoToCloset});

  final VoidCallback onGoToCloset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: DrapeColors.clayWash,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.clay.withValues(alpha: 0.3)),
      ),
      child: Text.rich(
        TextSpan(
          style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink),
          children: [
            const TextSpan(text: 'Add at least 2 pieces to your closet first. '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: onGoToCloset,
                child: Text('Go to closet',
                    style: context.text.bodyMedium!.copyWith(
                      color: DrapeColors.clay,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: DrapeColors.linen,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
      ),
      child: child,
    );
  }
}
