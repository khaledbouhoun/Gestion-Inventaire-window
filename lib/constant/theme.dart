import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';

/// Shared text styles. `mono` variants use tabular figures so codes and
/// quantities line up in table columns.
class AppText {
  AppText._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  // Type scale: 11 · 12 · 13 · 14 · 16 · 20. Weights 400 / 500 / 600.
  static const TextStyle pageTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColor.textPrimary,
  );
  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 12,
    color: AppColor.textSecondary,
  );
  static const TextStyle sectionLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColor.textMuted,
  );
  static const TextStyle tableHeader = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColor.slate500,
  );
  static const TextStyle body = TextStyle(
    fontSize: 13,
    color: AppColor.textPrimary,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColor.textPrimary,
  );
  static const TextStyle muted = TextStyle(
    fontSize: 12,
    color: AppColor.textSecondary,
  );
  /// Shelf-label style for article / location codes — the app's signature.
  static const TextStyle code = TextStyle(
    fontSize: 12,
    fontFamily: 'Consolas',
    fontFamilyFallback: ['Cascadia Mono', 'monospace'],
    color: AppColor.slate700,
    fontFeatures: tabular,
  );
  static const TextStyle number = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColor.textPrimary,
    fontFeatures: tabular,
  );
}

class AppTheme {
  AppTheme._();

  static const double radius = 8;

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColor.primary,
      primary: AppColor.primary,
      secondary: AppColor.primaryMid,
      surface: AppColor.surface,
      error: AppColor.danger,
    );

    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: const BorderSide(color: AppColor.border),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      primaryColor: AppColor.primary,
      scaffoldBackgroundColor: AppColor.canvas,
      canvasColor: AppColor.canvas,
      fontFamily: 'Segoe UI',
      visualDensity: VisualDensity.compact,
      splashFactory: NoSplash.splashFactory,
      hoverColor: AppColor.rowHover,
      textTheme: const TextTheme(
        headlineMedium: AppText.pageTitle,
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColor.textPrimary),
        titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColor.textPrimary),
        bodyLarge: TextStyle(fontSize: 14, color: AppColor.textPrimary),
        bodyMedium: AppText.body,
        bodySmall: AppText.muted,
        labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColor.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 2),
          side: const BorderSide(color: AppColor.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppColor.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColor.primary, width: 1.5),
        ),
        errorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColor.danger),
        ),
        labelStyle: const TextStyle(color: AppColor.textSecondary, fontSize: 14),
        hintStyle: const TextStyle(color: AppColor.textMuted, fontSize: 14),
        prefixIconColor: AppColor.textMuted,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryDark,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColor.primaryDark,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColor.slate700,
          backgroundColor: AppColor.surface,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          side: const BorderSide(color: AppColor.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColor.primaryDark,
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColor.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColor.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColor.border),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColor.slate900,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
        waitDuration: const Duration(milliseconds: 400),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColor.primary),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColor.primary : Colors.transparent,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: const BorderSide(color: AppColor.borderStrong, width: 1.5),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(AppColor.slate400.withValues(alpha: 0.6)),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(8),
      ),
      iconTheme: const IconThemeData(color: AppColor.slate500, size: 20),
      dividerTheme: const DividerThemeData(color: AppColor.border, thickness: 1, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
