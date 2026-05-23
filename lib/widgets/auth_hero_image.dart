import 'package:flutter/material.dart';

/// Hero image on login / register screens.
class AuthHeroImage extends StatelessWidget {
  const AuthHeroImage({
    super.key,
    this.margin,
    this.borderRadius = 40,
  });

  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  static const _assetPath = 'assets/images/login_bg.png';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Image.asset(
        _assetPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallback(),
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) return child;
          return Stack(
            fit: StackFit.expand,
            children: [
              _fallback(),
              const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD2BCA8),
            Color(0xFF8B7355),
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.checkroom_outlined, size: 64, color: Colors.white70),
      ),
    );
  }
}
