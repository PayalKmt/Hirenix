import 'package:flutter/material.dart';

class AppConstants {
  static const Color scaffoldBgColor = Color(0xFFF8F9FC);
  static const Color surfaceColor = Colors.white;
  static const Color appBlackColor = Color(0xFF1A1D2E);
  static const Color appRedColor = Color(0xFFE74C3C);
  static const Color primaryColor = Color(0xFF4A6CF7);
  static const Color secondaryColor = Color(0xFF7C3AED);
  static const Color textPrimaryColor = Color(0xFF1A1D2E);
  static Color textSecondaryColor = Colors.grey.shade500;
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color googleColor = Color(0xFFDB4437);
  static const Color linkedinColor = Color(0xFF0A66C2);
  static const Color successColor = Color(0xFF10B981);
  static const Color dividerColor = Color(0xFFE2E8F0);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color tealAccentColor = Color(0xFF0EA5A0);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, secondaryColor],
  );

  /// Soft, borderless "floating" shadow used instead of hard outlines so
  /// cards read as native surfaces rather than boxed dashboard templates.
  static List<BoxShadow> softShadow({double opacity = 0.05}) => [
        BoxShadow(
          color: appBlackColor.withValues(alpha: opacity),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];
}
