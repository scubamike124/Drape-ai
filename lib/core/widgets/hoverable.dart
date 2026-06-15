import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Wraps a child with a subtle hover lift/scale + pointer cursor (web/desktop).
/// Tap handling stays with the child's own GestureDetector.
class Hoverable extends StatefulWidget {
  const Hoverable({
    super.key,
    required this.child,
    this.scale = 1.025,
    this.lift = true,
    this.borderRadius,
  });

  final Widget child;
  final double scale;
  final bool lift;
  final BorderRadius? borderRadius;

  @override
  State<Hoverable> createState() => _HoverableState();
}

class _HoverableState extends State<Hoverable> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
            boxShadow: (_hovered && widget.lift)
                ? [
                    BoxShadow(
                      color: DrapeColors.ink.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
