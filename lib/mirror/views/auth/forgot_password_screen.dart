import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_gate_viewmodel.dart';
import '../../theme/mirror_colors.dart';
import '../../theme/mirror_text_styles.dart';
import '../../widgets/mirror_widgets.dart';
import '../../widgets/mirror_text_field.dart';

/// Reached from the Log In tab's "Forgot password?" link. Same header +
/// form language as [AuthScreen] so it doesn't feel like a different app.
///
/// Sends a real Firebase password-reset email, then switches into the
/// "check your email" confirmation state.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  String? _error;
  bool _sent = false;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_email.text.contains('@')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await context.read<AuthGateViewModel>().sendPasswordReset(
        _email.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _sent = true;
        _busy = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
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
              _Header(onBack: () => Navigator.of(context).pop()),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
                child: _sent
                    ? _SentState(email: _email.text.trim())
                    : _FormState(
                        email: _email,
                        error: _error,
                        busy: _busy,
                        onSubmit: _submit,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormState extends StatelessWidget {
  final TextEditingController email;
  final String? error;
  final bool busy;
  final VoidCallback onSubmit;

  const _FormState({
    required this.email,
    required this.error,
    required this.busy,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Enter the email on your account and we'll send you a link to reset your password.",
          style: MirrorText.body(MirrorColors.inkBody),
        ),
        const SizedBox(height: 22),
        MirrorTextField(
          hint: 'Email',
          controller: email,
          keyboardType: TextInputType.emailAddress,
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error!, style: MirrorText.bodySmall(Colors.redAccent)),
        ],
        const SizedBox(height: 20),
        MirrorPrimaryButton(
          label: busy ? 'Sending…' : 'Send reset link',
          onPressed: busy ? null : onSubmit,
        ),
      ],
    );
  }
}

class _SentState extends StatelessWidget {
  final String email;
  const _SentState({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: MirrorColors.terracottaAlpha(0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.mark_email_read_outlined,
            color: MirrorColors.terracotta,
            size: 28,
          ),
        ),
        const SizedBox(height: 18),
        Text('Check your email', style: MirrorText.h2Tight(MirrorColors.ink)),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            style: MirrorText.body(MirrorColors.inkBody),
            children: [
              const TextSpan(text: "We've sent a reset link to "),
              TextSpan(
                text: email,
                style: MirrorText.body(MirrorColors.ink)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const TextSpan(text: '. Follow it to set a new password.'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        MirrorPrimaryButton(
          label: 'Back to log in',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Terracotta header matching [AuthScreen]'s — a back arrow instead of a
/// tab switcher, since this screen only has the one path.
class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
      child: Container(
        height: 200,
        color: MirrorColors.terracotta,
        child: Stack(
          children: [
            Positioned(
              left: -50,
              top: -30,
              child: _blob(160, MirrorColors.darkBg.withValues(alpha: 0.16)),
            ),
            Positioned(
              right: -60,
              bottom: -60,
              child: _blob(180, MirrorColors.paper.withValues(alpha: 0.14)),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        'Reset your\npassword',
                        style: MirrorText.h2(Colors.white),
                      ),
                    ),
                  ],
                ),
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
