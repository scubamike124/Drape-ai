import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// The app's native launch screen: a calm, editorial reveal of the Drape mark
/// and wordmark on warm paper, then an automatic hand-off to sign-in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _markScale;
  late final Animation<double> _markFade;
  late final Animation<double> _wordFade;
  late final Animation<Offset> _wordRise;
  late final Animation<double> _underline;
  late final Animation<double> _tagFade;

  Timer? _advance;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

    _markScale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack)),
    );
    _markFade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.30, curve: Curves.easeOut));
    _wordFade = CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.65, curve: Curves.easeOut));
    _wordRise = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.35, 0.70, curve: Curves.easeOutCubic)),
    );
    _underline = CurvedAnimation(parent: _controller, curve: const Interval(0.55, 0.85, curve: Curves.easeOutCubic));
    _tagFade = CurvedAnimation(parent: _controller, curve: const Interval(0.70, 1.0, curve: Curves.easeOut));

    _controller.forward();
    _advance = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) context.go(Routes.auth);
    });
  }

  @override
  void dispose() {
    _advance?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrapeColors.paper,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Mark ──────────────────────────────────────────────
                Opacity(
                  opacity: _markFade.value,
                  child: Transform.scale(
                    scale: _markScale.value,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: DrapeColors.clayWash,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: DrapeColors.clay.withValues(alpha: 0.18),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.checkroom_rounded, size: 46, color: DrapeColors.clay),
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.xl),

                // ── Wordmark ──────────────────────────────────────────
                FadeTransition(
                  opacity: _wordFade,
                  child: SlideTransition(
                    position: _wordRise,
                    child: Column(
                      children: [
                        Text('Drape', style: DrapeTypography.serif(size: 44, weight: FontWeight.w600)),
                        const SizedBox(height: Spacing.sm),
                        SizedBox(
                          height: 2,
                          width: 120,
                          child: Align(
                            alignment: Alignment.center,
                            child: FractionallySizedBox(
                              widthFactor: _underline.value,
                              child: Container(color: DrapeColors.clay),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.md),

                // ── Tagline ───────────────────────────────────────────
                Opacity(
                  opacity: _tagFade.value,
                  child: Text(
                    'YOUR CLOSET, ORGANIZED',
                    style: DrapeTypography.eyebrow(color: DrapeColors.mist),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
