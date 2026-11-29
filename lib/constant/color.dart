import 'package:flutter/material.dart';

/// Softel palette: Softel cyan-blue on slate, with semantic tones.
///
/// The legacy names (`black`, `grey`, `primaryColor`, `redColor`,
/// `secendcolor`, ...) are kept as aliases so existing call sites keep
/// compiling; new UI code should use the semantic tokens.
class AppColor {
  AppColor._();

  // --- Surfaces -----------------------------------------------------------
  static const Color canvas = Color(0xFFF4F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8FAFC);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);
  static const Color rowHover = Color(0xFFF1F5F9);

  // --- Softel brand -----------------------------------------------------
  /// Softel cyan-blue. Brand mark, active states, selections, focus rings.
  static const Color primary = Color(0xFF009EE0);
  /// Darker Softel blue. Filled buttons and accent text (white text on it
  /// passes 4.5:1, which #009EE0 does not).
  static const Color primaryDark = Color(0xFF0369A1);
  /// Mid Softel blue for links / info accents.
  static const Color primaryMid = Color(0xFF0284C7);
  /// Soft Softel blue highlight (selected rows, active filters).
  static const Color primarySoft = Color(0xFFE0F2FE);

  /// Excel export green.
  static const Color excel = Color(0xFF16A34A);

  // --- Slate text / sidebar ----------------------------------------------
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);

  static const Color textPrimary = slate900;
  static const Color textSecondary = slate500;
  static const Color textMuted = slate400;

  // --- Semantic -----------------------------------------------------------
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0284C7);
  static const Color infoSoft = Color(0xFFE0F2FE);
  static const Color neutral = Color(0xFF475569);
  static const Color neutralSoft = Color(0xFFF1F5F9);
  static const Color violet = Color(0xFF7C3AED);
  static const Color violetSoft = Color(0xFFEDE9FE);

  // --- Legacy aliases -----------------------------------------------------
  static const Color black = slate900;
  static const Color grey = slate400;
  static const Color grey2 = border;
  static const Color white = surface;
  static const Color background = canvas;
  static const Color primaryColor = primaryDark;
  static const Color softelColor = primary;
  static const Color redColor = danger;
  static const Color successColor = success;
  static const Color warningColor = warning;
  static const Color secendcolor = slate900;
  static const Color thirdColor = dangerSoft;
}
