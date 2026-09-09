import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../widgets/mirror_widgets.dart';
import '../../widgets/mirror_text_field.dart';
import 'forgot_password_screen.dart';

enum AuthMode { signUp, logIn }

/// Combined create-account / log-in screen. Same header + form styling as
/// the reference design; switching between the two is a top segmented
/// control (matching the Verdict/Breakdown/Fixes tab style) instead of a
/// text link at the bottom.
///
/// Reached either directly (from onboarding/profile), or as the gate that
/// "Open camera" redirects to once a signed-out user has used up
/// [AuthGateViewModel.freeRatingsLimit] ratings — [gatedReason] is shown
/// under the header in that case so the ask feels earned.
class AuthScreen extends StatefulWidget {
  final AuthMode initialMode;
  final String? gatedReason;

  const AuthScreen({
    super.key,
    this.initialMode = AuthMode.signUp,
    this.gatedReason,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late AuthMode _mode = widget.initialMode;

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;
  String? _error;
  bool _busy = false;

  bool get _isSignUp => _mode == AuthMode.signUp;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _selectMode(AuthMode mode) {
    setState(() {
      _mode = mode;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final emailValid = _email.text.contains('@');
    if (_isSignUp) {
      if (_firstName.text.trim().isEmpty ||
          !emailValid ||
          _password.text.length < 6) {
        setState(
          () => _error =
              'Fill in your name, a valid email, and a 6+ char password.',
        );
        return;
      }
    } else {
      if (!emailValid || _password.text.isEmpty) {
        setState(() => _error = 'Enter a valid email and your password.');
        return;
      }
    }

    setState(() {
      _error = null;
      _busy = true;
    });

    final gate = context.read<AuthGateViewModel>();
    try {
      if (_isSignUp) {
        await gate.signUp(
          email: _email.text.trim(),
          password: _password.text,
          displayName: [
            _firstName.text.trim(),
            _lastName.text.trim(),
          ].where((p) => p.isNotEmpty).join(' '),
        );
      } else {
        await gate.login(email: _email.text.trim(), password: _password.text);
      }
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  void _continueWithGoogle() {
    // Google sign-in isn't enabled on the Firebase project yet. Faking a
    // login here would hand out real access (and bypass the free-rating
    // gate) without authenticating anyone, so it says so instead.
    setState(
      () => _error =
          "Google sign-in isn't available yet — use your email and password.",
    );
  }

  void _forgotPassword() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MirrorColors.paper,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(isSignUp: _isSignUp, subtitle: widget.gatedReason),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MirrorSegmentedControl(
                      options: const ['Sign Up', 'Log In'],
                      selected: _isSignUp ? 'Sign Up' : 'Log In',
                      onSelect: (v) => _selectMode(
                        v == 'Sign Up' ? AuthMode.signUp : AuthMode.logIn,
                      ),
                    ),
                    const SizedBox(height: 22),
                    GoogleSignInButton(
                      onPressed: _continueWithGoogle,
                      label: _isSignUp
                          ? 'Sign up with Google'
                          : 'Log in with Google',
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(child: Divider(color: MirrorColors.inkBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'or',
                            style: MirrorText.bodySmall(MirrorColors.inkMuted),
                          ),
                        ),
                        Expanded(child: Divider(color: MirrorColors.inkBorder)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: _isSignUp
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: MirrorTextField(
                                        hint: 'First name',
                                        controller: _firstName,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: MirrorTextField(
                                        hint: 'Last name',
                                        controller: _lastName,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    MirrorTextField(
                      hint: 'Email',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    MirrorTextField(
                      hint: 'Password',
                      controller: _password,
                      obscureText: _obscure,
                      suffix: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: MirrorColors.inkMuted,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    if (!_isSignUp) ...[
                      const SizedBox(height: 14),
                      _RememberMeRow(
                        value: _rememberMe,
                        onChanged: (v) => setState(() => _rememberMe = v),
                        onForgotPassword: _forgotPassword,
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: MirrorText.bodySmall(Colors.redAccent),
                      ),
                    ],
                    const SizedBox(height: 20),
                    MirrorPrimaryButton(
                      label: _busy
                          ? 'Please wait…'
                          : (_isSignUp ? 'Create account' : 'Log in'),
                      onPressed: _busy ? null : _submit,
                    ),
                    if (_isSignUp) ...[
                      const SizedBox(height: 18),
                      Text.rich(
                        TextSpan(
                          style: MirrorText.bodySmall(MirrorColors.inkMuted),
                          children: [
                            const TextSpan(
                              text: 'Signing up means you agree to the ',
                            ),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: MirrorText.bodySmall(
                                MirrorColors.ink,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Terms of Service',
                              style: MirrorText.bodySmall(
                                MirrorColors.ink,
                              ).copyWith(decoration: TextDecoration.underline),
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Remember me" checkbox + "Forgot password?" link, shown only in the
/// Log In tab — placed right under the password field, standard spot.
class _RememberMeRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onForgotPassword;

  const _RememberMeRow({
    required this.value,
    required this.onChanged,
    required this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => onChanged(!value),
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MirrorCheckbox(value: value),
              const SizedBox(width: 8),
              Text(
                'Remember me',
                style: MirrorText.bodySmall(MirrorColors.inkBody),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onForgotPassword,
          child: Text(
            'Forgot password?',
            style: MirrorText.bodySmall(MirrorColors.terracotta)
                .copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}

/// Small ink/terracotta checkbox matching Mirror's palette instead of the
/// default Material checkbox colours.
class _MirrorCheckbox extends StatelessWidget {
  final bool value;
  const _MirrorCheckbox({required this.value});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: value ? MirrorColors.terracotta : Colors.transparent,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: value ? MirrorColors.terracotta : MirrorColors.inkBorder,
          width: 1.4,
        ),
      ),
      alignment: Alignment.center,
      child: value
          ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
          : null,
    );
  }
}

/// Terracotta header with soft tone-on-tone blobs — same composition as
/// the reference (rounded card, big title, decorative shapes) but kept to
/// Mirror's narrow paper/ink/terracotta palette instead of new colours.
class _Header extends StatelessWidget {
  final bool isSignUp;
  final String? subtitle;
  const _Header({required this.isSignUp, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 168, // 70% of the original 240
        color: MirrorColors.terracotta,
        child: Stack(
          children: [
            Positioned(
              left: -50,
              top: -30,
              child: _blob(180, MirrorColors.darkBg.withValues(alpha: 0.16)),
            ),
            Positioned(
              right: -60,
              bottom: -50,
              child: _blob(200, MirrorColors.paper.withValues(alpha: 0.14)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSignUp ? 'Create an\naccount' : 'Welcome\nback',
                    style: MirrorText.h2(Colors.white),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      subtitle!,
                      style: MirrorText.bodyMedium(
                        Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
