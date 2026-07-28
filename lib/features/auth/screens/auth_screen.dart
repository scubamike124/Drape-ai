import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/router/routes.dart';
import '../../../core/supabase/admin_status.dart';
import '../../../core/supabase/auth_repository.dart';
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  // On web the auth screen is admin sign-in only — never sign-up.
  bool get _isSignIn => kIsWeb || _mode == AuthMode.signIn;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggle() => setState(() {
        _mode = _isSignIn ? AuthMode.signUp : AuthMode.signIn;
        _formKey.currentState?.reset();
      });

  // Real Supabase auth. Existing users land in the closet; new users go
  // through onboarding. The router redirect also enforces the session.
  Future<void> _continue() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final auth = AuthRepository.instance;
      if (_isSignIn) {
        await auth.signIn(email, password);
        if (kIsWeb) {
          // Web is an admin-only portal. Verify admin, else bounce with a note.
          await AdminStatus.instance.refresh();
          if (!mounted) return;
          if (AdminStatus.instance.isAdmin == true) {
            context.go(Routes.admin);
          } else {
            await auth.signOut();
            if (mounted) {
              context.showSnack(
                'Drape is a mobile app — download it from the home page. This portal is for admins only.',
              );
            }
          }
        } else if (mounted) {
          context.go(Routes.closet);
        }
      } else {
        final res = await auth.signUp(email, password, name: _nameController.text.trim());
        if (!mounted) return;
        // If email confirmation is on, there's no session yet.
        if (res.session == null) {
          context.showSnack('Check your email to confirm your account, then sign in.');
          setState(() => _mode = AuthMode.signIn);
        } else {
          context.go(Routes.onboarding);
        }
      }
    } on AuthException catch (e) {
      if (mounted) context.showSnack(e.message);
    } catch (e) {
      if (mounted) context.showSnack('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                        _Header(isSignIn: _isSignIn, isWeb: kIsWeb),
                        const SizedBox(height: Spacing.xl),
                        if (!kIsWeb) ...[
                          _SocialButton(
                            dark: true,
                            icon: const Icon(Icons.apple, color: DrapeColors.onEspresso, size: 22),
                            label: 'Continue with Apple',
                            onTap: () => context.showSnack('Social sign-in is coming soon — use email for now.'),
                          ),
                          const SizedBox(height: Spacing.md),
                          _SocialButton(
                            dark: false,
                            icon: const _GoogleGlyph(),
                            label: 'Continue with Google',
                            onTap: () => context.showSnack('Social sign-in is coming soon — use email for now.'),
                          ),
                          const SizedBox(height: Spacing.xl),
                          const _OrDivider(),
                          const SizedBox(height: Spacing.xl),
                        ],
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
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                decoration: const InputDecoration(hintText: 'you@example.com'),
                                validator: (v) => (v != null && v.contains('@') && v.contains('.'))
                                    ? null
                                    : 'Enter a valid email',
                              ),
                              const SizedBox(height: Spacing.lg),
                              const _FieldLabel('Password'),
                              const SizedBox(height: Spacing.sm),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                onFieldSubmitted: (_) => _continue(),
                                decoration: const InputDecoration(hintText: '••••••••'),
                                validator: (v) =>
                                    (v != null && v.length >= 6) ? null : 'At least 6 characters',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Spacing.xl),
                        _PrimaryButton(
                          label: _isSignIn ? 'Sign in' : 'Create account',
                          loading: _loading,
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
                        if (!kIsWeb) ...[
                          _SwitchModeRow(isSignIn: _isSignIn, onTap: _toggle),
                          const SizedBox(height: Spacing.xl),
                        ],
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
  const _Header({required this.isSignIn, this.isWeb = false});

  final bool isSignIn;
  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isWeb ? 'ADMIN ACCESS' : (isSignIn ? 'WELCOME BACK' : 'WELCOME TO DRAPE'),
            style: DrapeTypography.eyebrow()),
        const SizedBox(height: Spacing.md),
        Text.rich(
          TextSpan(
            children: isWeb
                ? [
                    TextSpan(text: 'Admin\n', style: DrapeTypography.serif(size: 40, weight: FontWeight.w600, height: 1.05)),
                    TextSpan(text: 'sign in.', style: DrapeTypography.serifItalic(size: 40, weight: FontWeight.w600, color: DrapeColors.ink, height: 1.05)),
                  ]
                : isSignIn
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
          isWeb
              ? 'Sign in with your admin account to manage Drape.'
              : (isSignIn ? 'Sign in to your closet.' : 'Create your account in seconds.'),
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
    final base = context.text.bodySmall;
    final link = base!.copyWith(decoration: TextDecoration.underline, fontWeight: FontWeight.w600);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('By continuing you agree to our ', style: base),
        GestureDetector(onTap: () => context.push(Routes.terms), child: Text('Terms', style: link)),
        Text(' and ', style: base),
        GestureDetector(onTap: () => context.push(Routes.privacy), child: Text('Privacy Policy', style: link)),
        Text('.', style: base),
      ],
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
  const _PrimaryButton({required this.label, required this.onTap, this.loading = false});

  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DrapeColors.espresso,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: loading ? null : onTap,
        child: SizedBox(
          height: 56,
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2, color: DrapeColors.onEspresso),
                  )
                : Text(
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
