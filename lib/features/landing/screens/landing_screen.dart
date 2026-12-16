import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Social links shown in the navbar + footer. Update the URLs with the real
/// Drape handles when available.
const List<(String, String, String)> _socials = [
  ('instagram', 'Instagram', 'https://instagram.com'),
  ('tiktok', 'TikTok', 'https://tiktok.com'),
  ('x', 'X', 'https://x.com'),
  ('facebook', 'Facebook', 'https://facebook.com'),
];

/// The Drape feature posters shown in the "In the app" gallery: (bundled asset,
/// network fallback URL, caption). The network fallback guarantees the image
/// shows even if the bundled asset didn't upload to the host correctly.
const String _heroImageUrl = 'https://i.ibb.co.com/GvHMhJVc/feature-tryon.png';
const List<(String, String, String)> _features = [
  ('assets/images/feature_tryon.jpg', _heroImageUrl, 'See it on you'),
  ('assets/images/feature_trybefore.jpg', 'https://i.ibb.co.com/xqMhQ8p3/feature-trybefore.png', 'Try before you wear'),
  ('assets/images/feature_closet.jpg', 'https://i.ibb.co.com/v4Wn0Jjn/feature-closet.png', 'Your closet, organized'),
  ('assets/images/feature_signin.jpg', 'https://i.ibb.co.com/gFRtRWQ6/feature-signin.png', 'Start your journey'),
];

/// Builds a poster image: tries the bundled asset first, then the network
/// fallback, then a labeled placeholder — so something always renders.
Widget _posterImage(String asset, String network, String label, BuildContext context) {
  Widget placeholder() => Container(
        color: DrapeColors.linen,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_outlined, color: DrapeColors.mist, size: 28),
            const SizedBox(height: Spacing.sm),
            Text(label, textAlign: TextAlign.center, style: context.text.bodyMedium!.copyWith(color: DrapeColors.slate)),
          ],
        ),
      );
  return Image.asset(
    asset,
    fit: BoxFit.cover,
    errorBuilder: (context, _, _) => Image.network(network, fit: BoxFit.cover, errorBuilder: (context, _, _) => placeholder()),
  );
}

Future<void> _launch(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// The marketing landing page — the app's first screen on web. Editorial cream
/// design with scroll-reveal animations, a floating 3D hero, and a feature
/// gallery. The only auth entry is the admin login in the footer.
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

  void _download() =>
      context.showSnack('The Drape app is coming soon to the App Store & Google Play.');

  void _adminLogin() => context.go('${Routes.auth}?mode=signin');

  void _scrollToHowItWorks() {
    final ctx = _howItWorksKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrapeColors.paper,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            const _NavBar(),
            _Hero(onDownload: _download, onSeeHowItWorks: _scrollToHowItWorks),
            _HowItWorks(key: _howItWorksKey),
            const _InTheApp(),
            _ClosingCta(onDownload: _download),
            _Footer(onAdminLogin: _adminLogin),
          ],
        ),
      ),
    );
  }
}

double _maxContentWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width.clamp(0, 1140).toDouble();

EdgeInsets _hPad(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return EdgeInsets.symmetric(horizontal: w > 700 ? 56 : Spacing.gutter);
}

// ── Animation helpers ────────────────────────────────────────────────────────

/// Fades + slides its child up the first time it scrolls into view.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.id, required this.child, this.delayMs = 0});

  final String id;
  final Widget child;
  final int delayMs;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Animation<double> _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<Offset> _slide =
      Tween(begin: const Offset(0, 0.10), end: Offset.zero).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
  bool _shown = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onVisible(double fraction) {
    if (_shown || fraction < 0.08) return;
    _shown = true;
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _c.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('reveal-${widget.id}'),
      onVisibilityChanged: (info) => _onVisible(info.visibleFraction),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

/// A gentle continuous vertical bob — gives floating elements life.
class _Float extends StatefulWidget {
  const _Float({required this.child, this.amplitude = 8});

  final Widget child;
  final double amplitude;

  @override
  State<_Float> createState() => _FloatState();
}

class _FloatState extends State<_Float> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeInOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (_a.value - 0.5) * 2 * widget.amplitude),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Scales + lifts on hover (web/desktop). No-op feel on touch.
class _HoverLift extends StatefulWidget {
  const _HoverLift({required this.child});

  final Widget child;

  @override
  State<_HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<_HoverLift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _hover ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ── Navbar ───────────────────────────────────────────────────────────────────

class _NavBar extends StatelessWidget {
  const _NavBar();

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
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(color: DrapeColors.clay, shape: BoxShape.circle),
                  ),
                  Text('Drape', style: DrapeTypography.serif(size: 24, weight: FontWeight.w600)),
                ],
              ),
              // Navbar holds only the social icons (admin login lives in the footer).
              Row(
                children: [
                  for (final s in _socials) _SocialIcon(brand: s.$1, label: s.$2, url: s.$3),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialIcon extends StatelessWidget {
  const _SocialIcon({required this.brand, required this.label, required this.url});

  final String brand;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Spacing.xs),
      child: IconButton(
        tooltip: label,
        splashRadius: 22,
        onPressed: () => _launch(url),
        icon: _BrandIcon(brand, size: 18, color: DrapeColors.slate),
      ),
    );
  }
}

/// Social brand glyphs drawn in code (no icon font / asset) so they always
/// render regardless of how assets are served by the host.
class _BrandIcon extends StatelessWidget {
  const _BrandIcon(this.brand, {this.size = 18, this.color = DrapeColors.slate});

  final String brand;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _BrandPainter(brand, color)));
  }
}

class _BrandPainter extends CustomPainter {
  _BrandPainter(this.brand, this.color);

  final String brand;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    Offset p(double x, double y) => Offset(x * s, y * s);

    switch (brand) {
      case 'instagram':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(3.5 * s, 3.5 * s, 20.5 * s, 20.5 * s), Radius.circular(6 * s)),
          stroke,
        );
        canvas.drawCircle(p(12, 12), 4.4 * s, stroke);
        canvas.drawCircle(p(16.6, 7.4), 1.1 * s, fill);
        break;
      case 'x':
        canvas.drawLine(p(5, 5), p(19, 19), stroke);
        canvas.drawLine(p(19, 5), p(5, 19), stroke);
        break;
      case 'facebook':
        final f = Path()
          ..moveTo(15.5 * s, 5 * s)
          ..quadraticBezierTo(11 * s, 4.2 * s, 11 * s, 9 * s)
          ..lineTo(11 * s, 19.5 * s);
        canvas.drawPath(f, stroke);
        canvas.drawLine(p(8, 10.5), p(15, 10.5), stroke);
        break;
      case 'tiktok':
        canvas.drawLine(p(11.5, 16.5), p(11.5, 5.5), stroke);
        final flag = Path()
          ..moveTo(11.5 * s, 5.5 * s)
          ..quadraticBezierTo(16 * s, 6 * s, 16.5 * s, 10 * s);
        canvas.drawPath(flag, stroke);
        canvas.drawCircle(p(9, 16.5), 2.6 * s, fill);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _BrandPainter old) => old.brand != brand || old.color != color;
}

// ── Hero ─────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.onDownload, required this.onSeeHowItWorks});

  final VoidCallback onDownload;
  final VoidCallback onSeeHowItWorks;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 900;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Reveal(id: 'hero-eyebrow', child: Text('YOUR CLOSET, ORGANIZED', style: DrapeTypography.eyebrow())),
        const SizedBox(height: Spacing.lg),
        _Reveal(id: 'hero-headline', delayMs: 80, child: _Headline(wide: wide)),
        const SizedBox(height: Spacing.lg),
        _Reveal(
          id: 'hero-sub',
          delayMs: 160,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              'Drape turns photos of your clothes into a smart wardrobe and styles outfits '
              'from what you already own. No shopping. No guessing.',
              style: context.text.bodyLarge!.copyWith(height: 1.6),
            ),
          ),
        ),
        const SizedBox(height: Spacing.xl),
        _Reveal(
          id: 'hero-cta',
          delayMs: 240,
          child: Wrap(
            spacing: Spacing.md,
            runSpacing: Spacing.md,
            children: [
              _HoverLift(child: _DarkPillButton(label: 'Download the app', onTap: onDownload, large: true)),
              _OutlinePillButton(label: 'See how it works', onTap: onSeeHowItWorks),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        _Reveal(id: 'hero-note', delayMs: 320, child: Text('Free to start · iOS & Android', style: context.text.bodySmall)),
      ],
    );

    final visual = _Reveal(id: 'hero-visual', delayMs: 120, child: const _HeroPoster());

    return Container(
      width: double.infinity,
      color: DrapeColors.paper,
      padding: _hPad(context).copyWith(top: Spacing.xl, bottom: Spacing.xxl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: text),
                    const SizedBox(width: Spacing.xxl),
                    Expanded(flex: 4, child: visual),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [text, const SizedBox(height: Spacing.xxl), visual],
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
    final size = wide ? 54.0 : 40.0;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Snap a photo.\n', style: DrapeTypography.serif(size: size, weight: FontWeight.w600, height: 1.04)),
          TextSpan(text: 'Build your digital closet ', style: DrapeTypography.serifItalic(size: size, weight: FontWeight.w600, height: 1.04)),
          TextSpan(text: 'in seconds.', style: DrapeTypography.serif(size: size, weight: FontWeight.w600, height: 1.04)),
        ],
      ),
    );
  }
}

/// The hero's floating, 3D-tilted feature poster with a soft glow behind it.
class _HeroPoster extends StatelessWidget {
  const _HeroPoster();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft coral glow.
          Container(
            width: 320,
            height: 420,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                DrapeColors.clay.withValues(alpha: 0.22),
                DrapeColors.clay.withValues(alpha: 0.0),
              ]),
            ),
          ),
          _Float(
            amplitude: 10,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(-0.16)
                ..rotateX(0.05),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.lg),
                    boxShadow: [
                      BoxShadow(color: DrapeColors.ink.withValues(alpha: 0.22), blurRadius: 48, offset: const Offset(-12, 28)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.lg),
                    child: AspectRatio(
                      aspectRatio: 760 / 1140,
                      child: _posterImage('assets/images/feature_tryon.jpg', _heroImageUrl, 'See it on you', context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── How it works ─────────────────────────────────────────────────────────────

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({super.key});

  static const _steps = [
    ('01', 'Scan', 'Scan up to 20 visible clothing items per photo. For larger closets, scan one section at a time.'),
    ('02', 'Organize', 'Drape detects visible garments, suggests categories, and helps you build a searchable digital wardrobe. Review the results for missed items.'),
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
              _Reveal(id: 'hiw-eyebrow', child: Text('HOW IT WORKS', style: DrapeTypography.eyebrow())),
              const SizedBox(height: Spacing.lg),
              _Reveal(
                id: 'hiw-title',
                delayMs: 80,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    'Three steps. One closet that finally makes sense.',
                    style: DrapeTypography.serif(size: wide ? 34 : 28, weight: FontWeight.w600, color: DrapeColors.onEspresso, height: 1.12),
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
                          Expanded(child: _Reveal(id: 'hiw-$i', delayMs: i * 120, child: _StepColumn(step: _steps[i]))),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < _steps.length; i++) ...[
                          _Reveal(id: 'hiw-$i', delayMs: i * 100, child: _StepColumn(step: _steps[i])),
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
        Text(step.$3, style: DrapeTypography.sans(size: 14, color: const Color(0xFFB8AD9D), height: 1.5)),
      ],
    );
  }
}

// ── In the app (feature gallery) ──────────────────────────────────────────────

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
              _Reveal(id: 'app-eyebrow', child: Text('IN THE APP', style: DrapeTypography.eyebrow())),
              const SizedBox(height: Spacing.lg),
              _Reveal(
                id: 'app-title',
                delayMs: 80,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    'Designed to feel like a private stylist in your pocket.',
                    style: DrapeTypography.serif(size: wide ? 34 : 28, weight: FontWeight.w600, height: 1.12),
                  ),
                ),
              ),
              const SizedBox(height: Spacing.xxl),
              LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth > 900 ? 4 : (c.maxWidth > 560 ? 2 : 1);
                  const gap = Spacing.lg;
                  final itemW = (c.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < _features.length; i++)
                        SizedBox(
                          width: itemW,
                          child: _Reveal(
                            id: 'poster-$i',
                            delayMs: (i % cols) * 100,
                            child: _HoverLift(
                              child: _FeaturePoster(
                                asset: _features[i].$1,
                                network: _features[i].$2,
                                label: _features[i].$3,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A framed marketing poster (portrait). Falls back to a labeled placeholder if
/// the asset hasn't been added yet, so the layout never breaks.
class _FeaturePoster extends StatelessWidget {
  const _FeaturePoster({required this.asset, required this.network, required this.label});

  final String asset;
  final String network;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.lg),
        boxShadow: [
          BoxShadow(color: DrapeColors.ink.withValues(alpha: 0.10), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: ColoredBox(
          color: DrapeColors.linen,
          child: AspectRatio(
            aspectRatio: 760 / 1140,
            child: _posterImage(asset, network, label, context),
          ),
        ),
      ),
    );
  }
}

// ── Closing CTA ────────────────────────────────────────────────────────────────

class _ClosingCta extends StatelessWidget {
  const _ClosingCta({required this.onDownload});

  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 820;
    return Container(
      width: double.infinity,
      color: DrapeColors.paper,
      padding: _hPad(context).copyWith(top: 64, bottom: 80),
      child: _Reveal(
        id: 'closing',
        child: Column(
          children: [
            Text('Your closet is waiting.', textAlign: TextAlign.center, style: DrapeTypography.serif(size: wide ? 40 : 32, weight: FontWeight.w600)),
            const SizedBox(height: Spacing.sm),
            Text('Free to start. One photo is all it takes.', textAlign: TextAlign.center, style: context.text.bodyLarge),
            const SizedBox(height: Spacing.xl),
            _HoverLift(child: _DarkPillButton(label: 'Download the app', onTap: onDownload, large: true)),
          ],
        ),
      ),
    );
  }
}

// ── Footer ───────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer({required this.onAdminLogin});

  final VoidCallback onAdminLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: DrapeColors.line))),
      padding: _hPad(context).copyWith(top: Spacing.xl, bottom: Spacing.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _maxContentWidth(context)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Drape', style: DrapeTypography.serif(size: 20, weight: FontWeight.w600)),
                  Row(
                    children: [
                      for (final s in _socials) _SocialIcon(brand: s.$1, label: s.$2, url: s.$3),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: Spacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Spacing.lg,
                runSpacing: Spacing.sm,
                children: [
                  _FooterLink('Privacy Policy', Routes.privacy),
                  _FooterLink('Terms & Conditions', Routes.terms),
                  _FooterLink('Disclaimer', Routes.disclaimer),
                  _FooterLink('Contact', Routes.contact),
                ],
              ),
              const SizedBox(height: Spacing.lg),
              const Divider(color: DrapeColors.line, height: 1),
              const SizedBox(height: Spacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Spacing.md,
                runSpacing: Spacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('© 2026 Drape. All rights reserved.', style: context.text.bodySmall),
                  GestureDetector(
                    onTap: onAdminLogin,
                    child: Text('Admin login',
                        style: context.text.bodySmall!.copyWith(color: DrapeColors.ink, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink(this.label, this.route);

  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(route),
      child: Text(label, style: context.text.bodySmall!.copyWith(color: DrapeColors.slate, fontWeight: FontWeight.w600)),
    );
  }
}

// ── Buttons ──────────────────────────────────────────────────────────────────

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
            style: DrapeTypography.sans(size: large ? 15 : 14, weight: FontWeight.w600, color: DrapeColors.onEspresso),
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
