import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Shared constants for the legal / info pages.
abstract final class Legal {
  static const appName = 'Drape';
  static const company = 'Drape';
  static const contactEmail = 'support@drape.app';
  static const lastUpdated = 'June 22, 2026';
}

/// A consistent, centered, editorial layout for the legal / info pages:
/// a logo header (back to home), a title + "last updated" line, the body
/// [sections], and a footer that cross-links the other pages.
class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.title,
    required this.intro,
    required this.sections,
    this.lastUpdated = Legal.lastUpdated,
  });

  final String title;
  final String intro;
  final List<Widget> sections;
  final String lastUpdated;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final hPad = w > 700 ? 56.0 : Spacing.gutter;
    return Scaffold(
      backgroundColor: DrapeColors.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const _LegalHeader(),
              const Divider(height: 1, color: DrapeColors.line),
              Padding(
                padding: EdgeInsets.fromLTRB(hPad, Spacing.xxl, hPad, Spacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title.toUpperCase(), style: DrapeTypography.eyebrow()),
                        const SizedBox(height: Spacing.sm),
                        Text(title, style: DrapeTypography.serif(size: w > 700 ? 40 : 32, weight: FontWeight.w600)),
                        const SizedBox(height: Spacing.sm),
                        Text('Last updated: $lastUpdated', style: context.text.bodySmall),
                        const SizedBox(height: Spacing.lg),
                        Text(intro, style: context.text.bodyLarge!.copyWith(height: 1.6)),
                        const SizedBox(height: Spacing.xl),
                        ...sections,
                      ],
                    ),
                  ),
                ),
              ),
              const _LegalFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalHeader extends StatelessWidget {
  const _LegalHeader();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final hPad = w > 700 ? 56.0 : Spacing.gutter;
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, Spacing.lg, hPad, Spacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.go(Routes.landing),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: const BoxDecoration(color: DrapeColors.clay, shape: BoxShape.circle),
                ),
                Text('Drape', style: DrapeTypography.serif(size: 22, weight: FontWeight.w600)),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => context.go(Routes.landing),
            icon: const Icon(Icons.arrow_back, size: 16, color: DrapeColors.slate),
            label: Text('Home',
                style: DrapeTypography.sans(size: 14, weight: FontWeight.w600, color: DrapeColors.slate)),
          ),
        ],
      ),
    );
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: DrapeColors.line))),
      padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter, vertical: Spacing.xl),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: Spacing.lg,
            runSpacing: Spacing.sm,
            children: const [
              _FooterLink('Privacy Policy', Routes.privacy),
              _FooterLink('Terms & Conditions', Routes.terms),
              _FooterLink('Disclaimer', Routes.disclaimer),
              _FooterLink('Contact', Routes.contact),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Text('© 2026 ${Legal.company}. All rights reserved.', style: context.text.bodySmall),
        ],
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
      child: Text(label,
          style: context.text.bodyMedium!.copyWith(color: DrapeColors.ink, fontWeight: FontWeight.w600)),
    );
  }
}

/// A titled section: a heading plus one or more body paragraphs.
class LegalSection extends StatelessWidget {
  const LegalSection({super.key, required this.title, required this.paragraphs, this.bullets = const []});

  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: DrapeTypography.serif(size: 22, weight: FontWeight.w600)),
          const SizedBox(height: Spacing.sm),
          for (final p in paragraphs) ...[
            Text(p, style: context.text.bodyMedium!.copyWith(height: 1.7, color: DrapeColors.slate)),
            const SizedBox(height: Spacing.sm),
          ],
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 7, right: 10),
                    child: Icon(Icons.circle, size: 6, color: DrapeColors.clay),
                  ),
                  Expanded(
                    child: Text(b, style: context.text.bodyMedium!.copyWith(height: 1.6, color: DrapeColors.slate)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A tappable email that copies itself to the clipboard.
class EmailLink extends StatelessWidget {
  const EmailLink(this.email, {super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: email));
        if (context.mounted) context.showSnack('Email copied: $email');
      },
      child: Text(
        email,
        style: context.text.bodyMedium!.copyWith(
          color: DrapeColors.clay,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
