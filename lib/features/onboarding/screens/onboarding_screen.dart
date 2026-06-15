import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/hex_color.dart';
import '../../../core/widgets/drape_chip.dart';
import '../../../core/widgets/vera_bubble.dart';
import '../../../data/mock/mock_data.dart';
import '../providers/onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;
  static const _pages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _pages - 1) {
      _pageController.nextPage(duration: Motion.base, curve: Curves.easeOut);
    } else {
      context.go(Routes.closet);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => context.go(Routes.closet),
            child: const Text('Skip'),
          ),
          const SizedBox(width: Spacing.sm),
        ],
      ),
      body: Column(
        children: [
          _ProgressDots(page: _page, total: _pages),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _page = i),
              children: const [
                _VibeStep(),
                _PaletteStep(),
                _SizesStep(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.gutter),
            child: FilledButton(
              onPressed: _next,
              child: Text(_page == _pages - 1 ? 'Enter Drape' : 'Continue'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: Motion.base,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == page ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == page ? DrapeColors.clay : DrapeColors.line,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}

class _VibeStep extends ConsumerWidget {
  const _VibeStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingControllerProvider).vibes;
    final notifier = ref.read(onboardingControllerProvider.notifier);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter),
      children: [
        const VeraMessage(message: 'How do you want to feel when you get dressed?'),
        const SizedBox(height: Spacing.xl),
        Text('Pick a few vibes', style: context.text.displaySmall),
        const SizedBox(height: Spacing.lg),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final v in MockData.vibeOptions)
              DrapeChoiceChip(
                label: v,
                selected: selected.contains(v),
                onTap: () => notifier.toggleVibe(v),
              ),
          ],
        ),
      ],
    );
  }
}

class _PaletteStep extends ConsumerWidget {
  const _PaletteStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingControllerProvider).palette;
    final notifier = ref.read(onboardingControllerProvider.notifier);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter),
      children: [
        const VeraMessage(message: 'Which colors keep showing up in things you love?'),
        const SizedBox(height: Spacing.xl),
        Text('Your palette', style: context.text.displaySmall),
        const SizedBox(height: Spacing.lg),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: Spacing.md,
          crossAxisSpacing: Spacing.md,
          children: [
            for (final hex in MockData.paletteOptions)
              GestureDetector(
                onTap: () => notifier.togglePalette(hex),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: hexColor(hex),
                        borderRadius: BorderRadius.circular(Radii.md),
                        border: Border.all(
                          color: selected.contains(hex) ? DrapeColors.clay : DrapeColors.line,
                          width: selected.contains(hex) ? 2.5 : 1,
                        ),
                      ),
                    ),
                    if (selected.contains(hex))
                      const Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.check_circle, size: 18, color: DrapeColors.clay),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SizesStep extends ConsumerWidget {
  const _SizesStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingControllerProvider);
    final notifier = ref.read(onboardingControllerProvider.notifier);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter),
      children: [
        const VeraMessage(message: 'And what sizes should I keep in mind?'),
        const SizedBox(height: Spacing.xl),
        Text('Your sizes', style: context.text.displaySmall),
        const SizedBox(height: Spacing.lg),
        _SizeField(label: 'Tops', value: answers.topSize, onChanged: notifier.setTopSize),
        const SizedBox(height: Spacing.md),
        _SizeField(label: 'Bottoms', value: answers.bottomSize, onChanged: notifier.setBottomSize),
        const SizedBox(height: Spacing.md),
        _SizeField(label: 'Shoes', value: answers.shoeSize, onChanged: notifier.setShoeSize),
      ],
    );
  }
}

class _SizeField extends StatelessWidget {
  const _SizeField({required this.label, required this.value, required this.onChanged});

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: context.text.labelSmall),
        const SizedBox(height: Spacing.xs),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          decoration: InputDecoration(hintText: 'e.g. ${_hintFor(label)}'),
        ),
      ],
    );
  }

  String _hintFor(String label) => switch (label) {
        'Tops' => 'M / 8',
        'Bottoms' => '28 / 30',
        _ => 'US 8',
      };
}
