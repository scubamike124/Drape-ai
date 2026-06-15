import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum AuthMode { signIn, signUp }

/// Sign in / sign up page. Design-only — actions just enter the app:
/// existing users → closet, new users → onboarding.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialMode = AuthMode.signIn});

  final AuthMode initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late AuthMode _mode = widget.initialMode;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool get _isSignIn => _mode == AuthMode.signIn;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggle() => setState(() {
        _mode = _isSignIn ? AuthMode.signUp : AuthMode.signIn;
        _formKey.currentState?.reset();
      });

  // Existing users land in the closet; new users go through onboarding.
  void _continue() {
    // Name is required to create an account.
    if (!_isSignIn && !(_formKey.currentState?.validate() ?? true)) return;
    context.go(_isSignIn ? Routes.closet : Routes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrapeColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onLogo: () => context.go(Routes.landing)),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: Spacing.xxl, horizontal: Spacing.gutter),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(isSignIn: _isSignIn),
                        const SizedBox(height: Spacing.xl),
                        _SocialButton(
                          dark: true,
                          icon: const Icon(Icons.apple, color: DrapeColors.onEspresso, size: 22),
                          label: 'Continue with Apple',
                          onTap: _continue,
                        ),
                        const SizedBox(height: Spacing.md),
                        _SocialButton(
                          dark: false,
                          icon: const _GoogleGlyph(),
                          label: 'Continue with Google',
                          onTap: _continue,
                        ),
                        const SizedBox(height: Spacing.xl),
                        const _OrDivider(),
                        const SizedBox(height: Spacing.xl),
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!_isSignIn) ...[
                                const _FieldLabel('Name'),
                                const SizedBox(height: Spacing.sm),
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  autovalidateMode: AutovalidateMode.onUserInteraction,
                                  decoration: const InputDecoration(hintText: 'Your name'),
                                  validator: (value) =>
                                      (value == null || value.trim().isEmpty) ? 'Please enter your name' : null,
                                ),
                                const SizedBox(height: Spacing.lg),
                              ],
                              const _FieldLabel('Email'),
                              const SizedBox(height: Spacing.sm),
                              const TextField(
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(hintText: 'you@example.com'),
                              ),
                              const SizedBox(height: Spacing.lg),
                              const _FieldLabel('Password'),
                              const SizedBox(height: Spacing.sm),
                              const TextField(
                                obscureText: true,
                                decoration: InputDecoration(hintText: '••••••••'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Spacing.xl),
                        _PrimaryButton(
                          label: _isSignIn ? 'Sign in' : 'Create account',
                          onTap: _continue,
                        ),
                        if (_isSignIn) ...[
                          const SizedBox(height: Spacing.md),
                          Center(
                            child: TextButton(
                              onPressed: () => context.showSnack('Password reset arrives with the backend.'),
                              child: Text(
                                'Forgot password?',
                                style: context.text.bodyMedium!.copyWith(
                                  color: DrapeColors.slate,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: Spacing.lg),
                        _SwitchModeRow(isSignIn: _isSignIn, onTap: _toggle),
                        const SizedBox(height: Spacing.xl),
                        _LegalLine(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onLogo});

  final VoidCallback onLogo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.gutter, vertical: Spacing.md),
      child: Row(
        children: [
          GestureDetector(
            onTap: onLogo,
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: const BoxDecoration(color: DrapeColors.clay, shape: BoxShape.circle),
                ),
                Text(
                  'Drape',
                  style: DrapeTypography.serifItalic(size: 22, weight: FontWeight.w600, color: DrapeColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isSignIn});

  final bool isSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isSignIn ? 'WELCOME BACK' : 'WELCOME TO DRAPE', style: DrapeTypography.eyebrow()),
        const SizedBox(height: Spacing.md),
        Text.rich(
          TextSpan(
            children: isSignIn
                ? [
                    TextSpan(text: 'Pick up where\n', style: DrapeTypography.serif(size: 40, weight: FontWeight.w600, height: 1.05)),
                    TextSpan(text: 'you left off.', style: DrapeTypography.serifItalic(size: 40, weight: FontWeight.w600, color: DrapeColors.ink, height: 1.05)),
                  ]
                : [
                    TextSpan(text: 'Start your\n', style: DrapeTypography.serif(size: 40, weight: FontWeight.w600, height: 1.05)),
                    TextSpan(text: 'digital closet.', style: DrapeTypography.serifItalic(size: 40, weight: FontWeight.w600, color: DrapeColors.ink, height: 1.05)),
                  ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          isSignIn ? 'Sign in to your closet.' : 'Create your account in seconds.',
          style: context.text.bodyLarge,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label.toUpperCase(), style: DrapeTypography.eyebrow(color: DrapeColors.slate));
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Text('OR', style: DrapeTypography.eyebrow(color: DrapeColors.mist)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _SwitchModeRow extends StatelessWidget {
  const _SwitchModeRow({required this.isSignIn, required this.onTap});

  final bool isSignIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(isSignIn ? 'New here? ' : 'Already have an account? ', style: context.text.bodyMedium),
        GestureDetector(
          onTap: onTap,
          child: Text(
            isSignIn ? 'Create an account' : 'Sign in',
            style: context.text.bodyMedium!.copyWith(
              color: DrapeColors.ink,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegalLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final underline = context.text.bodySmall!.copyWith(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: context.text.bodySmall,
        children: [
          const TextSpan(text: 'By continuing you agree to our '),
          TextSpan(text: 'Terms', style: underline),
          const TextSpan(text: ' and '),
          TextSpan(text: 'Privacy Policy', style: underline),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

// ── Buttons ──────────────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.dark, required this.icon, required this.label, required this.onTap});

  final bool dark;
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dark ? DrapeColors.espresso : DrapeColors.paper,
      shape: StadiumBorder(side: dark ? BorderSide.none : const BorderSide(color: DrapeColors.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: Spacing.sm),
              Text(
                label,
                style: DrapeTypography.sans(
                  size: 15,
                  weight: FontWeight.w600,
                  color: dark ? DrapeColors.onEspresso : DrapeColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.espresso,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(
              label,
              style: DrapeTypography.sans(size: 16, weight: FontWeight.w600, color: DrapeColors.onEspresso),
            ),
          ),
        ),
      ),
    );
  }
}

/// A simple multi-segment "G" stand-in (no asset). Reads as Google at a glance.
class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return Text(
      'G',
      style: DrapeTypography.sans(size: 20, weight: FontWeight.w700, color: const Color(0xFF4285F4)),
    );
  }
}
