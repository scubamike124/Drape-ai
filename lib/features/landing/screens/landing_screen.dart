import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/network_photo.dart';
import '../../../data/mock/mock_images.dart';

/// The marketing landing page — the app's first screen.
/// Replicates the Drape site: cream hero with a coral-italic headline,
/// an espresso "how it works" band, an app-preview grid, and a closing CTA.
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _scrollController = ScrollController();
  final _howItWorksKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _enter() => context.go('${Routes.auth}?mode=signup');

  void _scrollToHowItWorks() {
    final ctx = _howItWorksKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrapeColors.paper,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            _TopBar(onSignUp: _enter),
            _Hero(onSignUp: _enter, onSeeHowItWorks: _scrollToHowItWorks),
            _HowItWorks(key: _howItWorksKey),
            const _InTheApp(),
            _ClosingCta(onSignUp: _enter),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

double _maxContentWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width.clamp(0, 1100).toDouble();

EdgeInsets _hPad(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return EdgeInsets.symmetric(horizontal: w > 700 ? 56 : Spacing.gutter);
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onSignUp});

  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _hPad(context).copyWith(top: Spacing.lg, bottom: Spacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Drape', style: DrapeTypography.serif(size: 24, weight: FontWeight.w600)),
              _DarkPillButton(label: 'Sign up', onTap: onSignUp),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onSignUp, required this.onSeeHowItWorks});

  final VoidCallback onSignUp;
  final VoidCallback onSeeHowItWorks;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 820;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('YOUR CLOSET, ORGANIZED', style: DrapeTypography.eyebrow()),
        const SizedBox(height: Spacing.lg),
        _Headline(wide: wide),
        const SizedBox(height: Spacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            'Drape turns photos of your clothes into a smart wardrobe and styles '
            'outfits from what you already own. No shopping. No guessing.',
            style: context.text.bodyLarge,
          ),
        ),
        const SizedBox(height: Spacing.xl),
        Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.md,
          children: [
            _DarkPillButton(label: 'Sign up — it’s free', onTap: onSignUp, large: true),
            _OutlinePillButton(label: 'See how it works', onTap: onSeeHowItWorks),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text('No credit card · Takes 60 seconds', style: context.text.bodySmall),
      ],
    );

    final image = _HeroImage();

    return Container(
      width: double.infinity,
      color: DrapeColors.paper,
      padding: _hPad(context).copyWith(top: Spacing.xxl, bottom: Spacing.xxl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: text),
                    const SizedBox(width: Spacing.xxl),
                    Expanded(flex: 4, child: image),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    const SizedBox(height: Spacing.xl),
                    image,
                  ],
                ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final size = wide ? 52.0 : 40.0;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Snap a photo.\n', style: DrapeTypography.serif(size: size, weight: FontWeight.w600, height: 1.05)),
          TextSpan(
            text: 'Build your digital closet ',
            style: DrapeTypography.serifItalic(size: size, weight: FontWeight.w600, height: 1.05),
          ),
          TextSpan(text: 'in seconds.', style: DrapeTypography.serif(size: size, weight: FontWeight.w600, height: 1.05)),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/hero_closet.jpg',
              fit: BoxFit.cover,
              // Until the file is dropped in, fall back to a placeholder.
              errorBuilder: (_, _, _) =>
                  NetworkPhoto(url: MockImages.seeded('drape-hero', w: 800, h: 800)),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 28),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: DrapeColors.espresso.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '12 items detected · 4 outfits generated',
                  style: context.text.labelSmall!.copyWith(color: DrapeColors.onEspresso, letterSpacing: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({super.key});

  static const _steps = [
    ('01', 'Scan', 'Open the camera and snap your shirts, jackets, jeans, shoes — one photo, or your whole closet at once.'),
    ('02', 'Organize', 'Drape detects each garment, categorizes it, and quietly builds a searchable digital wardrobe.'),
    ('03', 'Style', 'Get outfit suggestions tailored to your weather, plans, and the pieces you actually own.'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 820;
    return Container(
      width: double.infinity,
      color: DrapeColors.espresso,
      padding: _hPad(context).copyWith(top: 72, bottom: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HOW IT WORKS', style: DrapeTypography.eyebrow()),
              const SizedBox(height: Spacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'Three steps. One closet that finally makes sense.',
                  style: DrapeTypography.serif(
                    size: wide ? 34 : 28,
                    weight: FontWeight.w600,
                    color: DrapeColors.onEspresso,
                    height: 1.12,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xxl),
              wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          if (i > 0) const SizedBox(width: Spacing.xl),
                          Expanded(child: _StepColumn(step: _steps[i])),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        for (final s in _steps) ...[
                          _StepColumn(step: s),
                          const SizedBox(height: Spacing.xl),
                        ],
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepColumn extends StatelessWidget {
  const _StepColumn({required this.step});

  final (String, String, String) step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Color(0x33F3EBDC), height: 1),
        const SizedBox(height: Spacing.md),
        Text(step.$1, style: DrapeTypography.sans(size: 13, weight: FontWeight.w600, color: DrapeColors.clay)),
        const SizedBox(height: Spacing.md),
        Text(step.$2, style: DrapeTypography.serif(size: 22, weight: FontWeight.w600, color: DrapeColors.onEspresso)),
        const SizedBox(height: Spacing.sm),
        Text(
          step.$3,
          style: DrapeTypography.sans(size: 14, color: const Color(0xFFB8AD9D), height: 1.5),
        ),
      ],
    );
  }
}

class _InTheApp extends StatelessWidget {
  const _InTheApp();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 820;
    return Container(
      width: double.infinity,
      color: DrapeColors.paper,
      padding: _hPad(context).copyWith(top: 72, bottom: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('IN THE APP', style: DrapeTypography.eyebrow()),
              const SizedBox(height: Spacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'Designed to feel like a private stylist in your pocket.',
                  style: DrapeTypography.serif(size: wide ? 34 : 28, weight: FontWeight.w600, height: 1.12),
                ),
              ),
              const SizedBox(height: Spacing.xxl),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: wide ? 3 : 2,
                mainAxisSpacing: Spacing.lg,
                crossAxisSpacing: Spacing.lg,
                children: const [
                  _AppPreview(seed: 'app-1', caption: 'Wardrobe, instantly searchable'),
                  _AppPreview(seed: 'app-2', caption: 'Looks for the week'),
                  _AppPreview(seed: 'app-3', caption: 'Wear what you love, smartly'),
                  _AppPreview(seed: 'app-4', caption: 'Try it on first'),
                  _AppPreview(seed: 'app-5', caption: 'Your Style DNA'),
                  _AppPreview(seed: 'app-6', caption: 'Pack in minutes'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppPreview extends StatelessWidget {
  const _AppPreview({required this.seed, required this.caption});

  final String seed;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(url: MockImages.seeded(seed, w: 600, h: 600)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, DrapeColors.espresso.withValues(alpha: 0.7)],
                ),
              ),
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: context.text.labelSmall!.copyWith(color: DrapeColors.onEspresso, letterSpacing: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClosingCta extends StatelessWidget {
  const _ClosingCta({required this.onSignUp});

  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 820;
    return Container(
      width: double.infinity,
      color: DrapeColors.paper,
      padding: _hPad(context).copyWith(top: 64, bottom: 80),
      child: Column(
        children: [
          Text(
            'Your closet is waiting.',
            textAlign: TextAlign.center,
            style: DrapeTypography.serif(size: wide ? 40 : 32, weight: FontWeight.w600),
          ),
          const SizedBox(height: Spacing.sm),
          Text('Free to start. One photo is all it takes.',
              textAlign: TextAlign.center, style: context.text.bodyLarge),
          const SizedBox(height: Spacing.xl),
          _DarkPillButton(label: 'Sign up free', onTap: onSignUp, large: true),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: DrapeColors.line)),
      ),
      padding: _hPad(context).copyWith(top: Spacing.lg, bottom: Spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Drape', style: DrapeTypography.serif(size: 18, weight: FontWeight.w600)),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('${Routes.auth}?mode=signin'),
                    child: Text('Sign in', style: context.text.bodySmall),
                  ),
                  const SizedBox(width: Spacing.md),
                  Text('Contact', style: context.text.bodySmall),
                ],
              ),
              Text('© 2026 Drape', style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Buttons ──────────────────────────────────────────────────────────────

class _DarkPillButton extends StatelessWidget {
  const _DarkPillButton({required this.label, required this.onTap, this.large = false});

  final String label;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.espresso,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: large ? 28 : 20, vertical: large ? 16 : 11),
          child: Text(
            label,
            style: DrapeTypography.sans(
              size: large ? 15 : 14,
              weight: FontWeight.w600,
              color: DrapeColors.onEspresso,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinePillButton extends StatelessWidget {
  const _OutlinePillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const StadiumBorder(side: BorderSide(color: DrapeColors.ink)),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Text(label, style: DrapeTypography.sans(size: 15, weight: FontWeight.w600, color: DrapeColors.ink)),
        ),
      ),
    );
  }
}
