import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../extensions/build_context_x.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Global top navigation: the "• Drape" wordmark (→ closet/home) plus the
/// section links with a hover effect. Shown above every main screen.
class DrapeTopNav extends StatelessWidget {
  const DrapeTopNav({super.key, this.showBack = false});

  /// When true, shows a back arrow at the far left (for pushed pages).
  final bool showBack;

  static const links = <(String, String)>[
    ('Today', Routes.outfits),
    ('Try-On', Routes.tryOn),
    ('DNA', Routes.dna),
    ('Plan', Routes.planPath),
    ('Pack', Routes.planPath),
    ('Shop', Routes.shopPath),
    ('Wishlist', Routes.wishlistPath),
    ('Recap', Routes.recapPath),
    ('Explore', Routes.explorePath),
    ('Account', Routes.profile),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 900;
    final canPop = context.canPop();

    return Container(
      decoration: const BoxDecoration(
        color: DrapeColors.paper,
        border: Border(bottom: BorderSide(color: DrapeColors.line)),
      ),
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : Spacing.gutter, vertical: Spacing.md),
      child: Row(
        children: [
          if (showBack && canPop) ...[
            _IconBack(onTap: () => context.pop()),
            const SizedBox(width: Spacing.sm),
          ],
          // Wordmark → home (closet)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => context.go(Routes.closet),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(color: DrapeColors.clay, shape: BoxShape.circle),
                  ),
                  Text('Drape',
                      style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink)),
                ],
              ),
            ),
          ),
          const Spacer(),
          Flexible(
            flex: wide ? 0 : 1,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                children: [
                  for (final (label, path) in links) _NavLink(label: label, path: path),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBack extends StatelessWidget {
  const _IconBack({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: DrapeColors.linen,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: DrapeColors.line),
          ),
          child: const Icon(Icons.arrow_back, size: 18, color: DrapeColors.ink),
        ),
      ),
    );
  }
}

/// A nav link that turns coral on hover.
class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.path});

  final String label;
  final String path;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.path),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(left: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? DrapeColors.clayWash : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            widget.label,
            style: context.text.bodyMedium!.copyWith(
              color: _hovered ? DrapeColors.clay : DrapeColors.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
