import 'package:flutter/material.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../widgets/legal_page.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LegalPage(
      title: 'Contact',
      intro:
          'We’d love to hear from you. Whether it’s a question, feedback, a bug, or help with your '
          'account or subscription, reach out and our team will get back to you.',
      sections: const [
        _ContactCard(
          icon: Icons.email_outlined,
          title: 'Email support',
          body: 'The fastest way to reach us. Tap to copy the address.',
          email: Legal.contactEmail,
        ),
        _ContactCard(
          icon: Icons.schedule_outlined,
          title: 'Response time',
          body: 'We typically respond within 1–2 business days.',
        ),
        _ContactCard(
          icon: Icons.help_outline,
          title: 'Account & billing',
          body: 'For subscription or billing questions, include the email associated with your account '
              'so we can help faster. Subscriptions bought through an app store are managed in that '
              'store’s account settings.',
        ),
      ],
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.icon, required this.title, required this.body, this.email});

  final IconData icon;
  final String title;
  final String body;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.md),
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: DrapeColors.linen,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: DrapeColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: DrapeColors.clayWash, borderRadius: BorderRadius.circular(Radii.sm)),
            child: Icon(icon, color: DrapeColors.clay, size: 22),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium!.copyWith(color: DrapeColors.ink)),
                const SizedBox(height: 4),
                Text(body, style: context.text.bodyMedium!.copyWith(height: 1.6, color: DrapeColors.slate)),
                if (email != null) ...[
                  const SizedBox(height: Spacing.sm),
                  EmailLink(email!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
