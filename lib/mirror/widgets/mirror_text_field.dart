import 'package:flutter/material.dart';

import '../theme/mirror_colors.dart';
import '../theme/mirror_text_styles.dart';

/// Rounded, filled input field — the auth screens' equivalent of
/// [MirrorPrimaryButton]: one consistent look for every text field
/// (name, email, password) instead of each screen rolling its own.
class MirrorTextField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? suffix;
  final String? errorText;

  const MirrorTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.suffix,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: MirrorText.body(MirrorColors.ink),
      cursorColor: MirrorColors.terracotta,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: MirrorText.body(MirrorColors.inkMuted),
        errorText: errorText,
        filled: true,
        fillColor: MirrorColors.inkAlpha(0.045),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: MirrorColors.terracotta, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
      ),
    );
  }
}

/// Outlined "Sign in with Google" pill — placeholder glyph in place of the
/// official Google asset (swap for the real one before shipping; see
/// Google's brand guidelines for the "Sign in with Google" button).
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const GoogleSignInButton({super.key, required this.onPressed, this.label = 'Sign in with Google'});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: MirrorColors.paper,
          side: BorderSide(color: MirrorColors.inkBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _GoogleGlyph(),
            const SizedBox(width: 10),
            Text(label, style: MirrorText.button(MirrorColors.ink)),
          ],
        ),
      ),
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: Icon(Icons.g_mobiledata_rounded, size: 26, color: MirrorColors.terracotta),
    );
  }
}
