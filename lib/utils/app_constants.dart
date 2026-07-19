import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
// Theme Extension — access via AppTheme.of(context)
// ─────────────────────────────────────────────────────────────
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color foreground;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color primary;
  final Color primaryForeground;
  final Color destructive;

  const AppColors({
    required this.background,
    required this.surface,
    required this.foreground,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.primary,
    required this.primaryForeground,
    required this.destructive,
  });

  static const dark = AppColors(
    background: Color(0xFF141821),
    surface: Color(0xFF1C2130),
    foreground: Color(0xFFF1F3F5),
    muted: Color(0xFF262D3D),
    mutedForeground: Color(0xFF8A92A3),
    border: Color(0xFF30384A),
    primary: Color(0xFFF5A623),
    primaryForeground: Color(0xFF141821),
    destructive: Color(0xFFDC4A4A),
  );

  static const light = AppColors(
    background: Color(0xFFF5F3F0),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF1A1F29),
    muted: Color(0xFFEDEFF2),
    mutedForeground: Color(0xFF6B7380),
    border: Color(0xFFD0D4DA),
    primary: Color(0xFFD9822B),
    primaryForeground: Color(0xFFFFFFFF),
    destructive: Color(0xFFC93A3A),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? foreground,
    Color? muted,
    Color? mutedForeground,
    Color? border,
    Color? primary,
    Color? primaryForeground,
    Color? destructive,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      destructive: destructive ?? this.destructive,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground: Color.lerp(primaryForeground, other.primaryForeground, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Convenience accessor
// ─────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>()!;
  }
}

// ─────────────────────────────────────────────────────────────
// Static constants (shared across themes)
// ─────────────────────────────────────────────────────────────
class AppConstants {
  AppConstants._();

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color googleColor = Color(0xFFDB4437);
  static const Color linkedinColor = Color(0xFF0A66C2);

  static Color gradeColor(int percentage) {
    if (percentage >= 80) return success;
    if (percentage >= 50) return warning;
    return const Color(0xFFC93A3A);
  }

  static Color severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return const Color(0xFFC93A3A);
      case 'high':
        return warning;
      case 'medium':
        return const Color(0xFFD9822B);
      default:
        return const Color(0xFF6B7380);
    }
  }
}
