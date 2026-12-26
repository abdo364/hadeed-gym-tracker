import 'package:flutter/material.dart';

/// Core color palette: near-black background, dark gray cards,
/// neon lime primary accent, gold for PRs.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0A0A0C);
  static const Color surface = Color(0xFF15151A);
  static const Color surfaceElevated = Color(0xFF1E1E25);
  static const Color surfaceHighlight = Color(0xFF282832);
  static const Color border = Color(0xFF2A2A34);

  /// Energetic neon lime accent
  static const Color lime = Color(0xFFC6FF00);
  static const Color limeDark = Color(0xFF9ECC00);
  static const Color limeMuted = Color(0x22C6FF00);

  /// Gold for PRs
  static const Color gold = Color(0xFFFFD700);
  static const Color goldMuted = Color(0x26FFD700);

  /// Set types
  static const Color warmup = Color(0xFFF59E0B);
  static const Color warmupMuted = Color(0x26F59E0B);
  static const Color drop = Color(0xFF38BDF8);
  static const Color dropMuted = Color(0x2638BDF8);

  /// Text
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFA0A0B0);
  static const Color textMuted = Color(0xFF6B6B7A);

  /// Semantic
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerMuted = Color(0x24EF4444);
  static const Color success = Color(0xFF22C55E);
}
