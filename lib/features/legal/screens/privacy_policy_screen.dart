import 'package:flutter/material.dart';

import '../widgets/legal_page.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LegalPage(
      title: 'Privacy Policy',
      intro:
          'This Privacy Policy explains how ${Legal.appName} (“we”, “us”, “our”) collects, '
          'uses, and protects your information when you use our mobile application and '
          'website. By using ${Legal.appName}, you agree to the practices described here.',
      sections: const [
        LegalSection(
          title: '1. Information we collect',
          paragraphs: ['We collect the following information to provide and improve the service:'],
          bullets: [
            'Account details: your name, email address, and authentication credentials.',
            'Wardrobe content: photos of your clothing and the items, categories, colors, and notes derived from them.',
            'Usage data: features used, AI requests (scans and try-ons), and in-app activity.',
            'Subscription data: your plan, status, and billing records (we do not store full payment card details).',
            'Device & technical data: device type, app version, and basic diagnostic logs.',
          ],
        ),
        LegalSection(
          title: '2. How we use your information',
          paragraphs: ['We use your information to:'],
          bullets: [
            'Provide core features — building your digital closet, generating outfits, and virtual try-ons.',
            'Process your clothing photos through AI models to detect and catalog garments.',
            'Manage your account, subscription, and usage limits.',
            'Improve, secure, and troubleshoot the service.',
            'Communicate with you about your account or important changes.',
          ],
        ),
        LegalSection(
          title: '3. AI processing',
          paragraphs: [
            'To analyze closet photos and generate try-on images, your images may be processed by '
                'third-party AI providers on our behalf. Images are sent securely for processing and are '
                'used to return results to you. We do not sell your photos or use them for advertising.',
          ],
        ),
        LegalSection(
          title: '4. Storage & third parties',
          paragraphs: [
            'Your data is stored using trusted infrastructure providers (including our backend and '
                'storage provider). We share data only with service providers who help us operate the app '
                '(such as cloud hosting, storage, and AI processing), and only as needed to deliver the service.',
          ],
        ),
        LegalSection(
          title: '5. Data retention',
          paragraphs: [
            'We keep your information for as long as your account is active. You can delete items or '
                'request deletion of your account at any time, after which we remove your personal data '
                'except where we must retain records to comply with legal obligations.',
          ],
        ),
        LegalSection(
          title: '6. Your rights',
          paragraphs: ['Depending on your location, you may have the right to:'],
          bullets: [
            'Access, correct, or delete your personal data.',
            'Export a copy of your data.',
            'Withdraw consent or object to certain processing.',
            'Lodge a complaint with a data protection authority.',
          ],
        ),
        LegalSection(
          title: '7. Children’s privacy',
          paragraphs: [
            '${Legal.appName} is not directed to children under 13 (or the minimum age required in your '
                'country). We do not knowingly collect data from children.',
          ],
        ),
        LegalSection(
          title: '8. Changes to this policy',
          paragraphs: [
            'We may update this Privacy Policy from time to time. We will revise the “last updated” date '
                'above and, where appropriate, notify you in the app.',
          ],
        ),
        LegalSection(
          title: '9. Contact us',
          paragraphs: [
            'Questions about your privacy or this policy? Email us at ${Legal.contactEmail} '
                'or visit our Contact page.',
          ],
        ),
      ],
    );
  }
}
