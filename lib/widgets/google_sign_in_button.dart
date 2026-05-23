import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';

/// Compact square Google button (login landing page).
class GoogleSignInIconButton extends StatelessWidget {
  const GoogleSignInIconButton({super.key});

  Future<void> _signIn(BuildContext context) async {
    final auth = context.read<AuthController>();
    if (auth.isLoading) return;

    final success = await auth.signInWithGoogle();
    if (!context.mounted) return;

    if (!success) {
      final msg = auth.errorMessage;
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: isLoading ? null : () => _signIn(context),
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 60,
          width: 72,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Image.network(
                    'https://img.icons8.com/color/48/000000/google-logo.png',
                    width: 24,
                    height: 24,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.g_mobiledata, size: 32),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Full-width outlined Google button (forms).
class GoogleSignInOutlinedButton extends StatelessWidget {
  const GoogleSignInOutlinedButton({super.key});

  Future<void> _signIn(BuildContext context) async {
    final auth = context.read<AuthController>();
    if (auth.isLoading) return;

    final success = await auth.signInWithGoogle();
    if (!context.mounted) return;

    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    final msg = auth.errorMessage;
    if (msg != null && msg.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : () => _signIn(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black87,
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        icon: Image.network(
          'https://img.icons8.com/color/48/000000/google-logo.png',
          width: 22,
          height: 22,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.g_mobiledata, size: 26),
        ),
        label: Text(
          'Continue with Google',
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
