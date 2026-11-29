import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/model/product.dart' show formatQte;

/// Semantic tone shared by badges, KPI cards and dialogs.
enum AppTone { primary, success, warning, danger, info, neutral, violet }

extension AppToneColors on AppTone {
  Color get fg => switch (this) {
        AppTone.primary => AppColor.primaryDark,
        AppTone.success => AppColor.success,
        AppTone.warning => AppColor.warning,
        AppTone.danger => AppColor.danger,
        AppTone.info => AppColor.info,
        AppTone.neutral => AppColor.neutral,
        AppTone.violet => AppColor.violet,
      };

  Color get bg => switch (this) {
        AppTone.primary => AppColor.primarySoft,
        AppTone.success => AppColor.successSoft,
        AppTone.warning => AppColor.warningSoft,
        AppTone.danger => AppColor.dangerSoft,
        AppTone.info => AppColor.infoSoft,
        AppTone.neutral => AppColor.neutralSoft,
        AppTone.violet => AppColor.violetSoft,
      };
}

/// Small rounded pill used for statuses, roles and categories.
class AppStatusBadge extends StatelessWidget {
  final String label;
  final AppTone tone;
  final IconData? icon;
  final bool dot;

  /// Solid tone background with white text (stronger emphasis).
  final bool solid;

  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.icon,
    this.dot = false,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = solid ? Colors.white : tone.fg;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: solid ? 4 : 2),
      decoration: BoxDecoration(
        color: solid ? tone.fg : tone.bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: solid ? FontWeight.w600 : FontWeight.w500,
                color: fg,
                fontFeatures: AppText.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated quantity pill. Shows "—" when no quantity is known, so the
/// quantity is never folded into the product designation.
class AppQuantityPill extends StatelessWidget {
  final double? value;
  final AppTone? tone;
  final String? prefix;
  final bool signed;

  /// Tinted box in the tone color (used on État Inventaire).
  final bool filled;

  const AppQuantityPill({
    super.key,
    required this.value,
    this.tone,
    this.prefix,
    this.signed = false,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final v = value;
    final effectiveTone = tone ??
        (v == null
            ? AppTone.neutral
            : v <= 0
                ? AppTone.danger
                : AppTone.neutral);
    final sign = signed && v != null && v > 0 ? '+' : '';
    final text = v == null ? '—' : '${prefix ?? ''}$sign${formatQte(v)}';

    if (filled) {
      return Container(
        constraints: const BoxConstraints(minWidth: 52),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: v == null ? AppColor.surfaceMuted : effectiveTone.bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: v == null ? AppColor.border : effectiveTone.fg.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: v == null ? AppColor.textMuted : effectiveTone.fg,
            fontFeatures: AppText.tabular,
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 44),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      alignment: Alignment.centerRight,
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: v == null
              ? AppColor.textMuted
              : effectiveTone == AppTone.neutral
                  ? AppColor.textPrimary
                  : effectiveTone.fg,
          fontFeatures: AppText.tabular,
        ),
      ),
    );
  }
}

/// Monospace-ish code chip, e.g. "# 100234".
class AppCodeChip extends StatelessWidget {
  final String code;
  final bool hash;
  const AppCodeChip(this.code, {super.key, this.hash = true});

  @override
  Widget build(BuildContext context) {
    return Text(
      code,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.code,
    );
  }
}
