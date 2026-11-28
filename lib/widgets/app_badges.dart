import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/model/product.dart' show formatQte;

/// Semantic tone shared by badges, KPI cards and dialogs.
enum AppTone { primary, success, warning, danger, info, neutral }

extension AppToneColors on AppTone {
  Color get fg => switch (this) {
        AppTone.primary => AppColor.primary,
        AppTone.success => AppColor.success,
        AppTone.warning => AppColor.warning,
        AppTone.danger => AppColor.danger,
        AppTone.info => AppColor.info,
        AppTone.neutral => AppColor.neutral,
      };

  Color get bg => switch (this) {
        AppTone.primary => AppColor.primarySoft,
        AppTone.success => AppColor.successSoft,
        AppTone.warning => AppColor.warningSoft,
        AppTone.danger => AppColor.dangerSoft,
        AppTone.info => AppColor.infoSoft,
        AppTone.neutral => AppColor.neutralSoft,
      };
}

/// Small rounded pill used for statuses, roles and categories.
class AppStatusBadge extends StatelessWidget {
  final String label;
  final AppTone tone;
  final IconData? icon;
  final bool dot;

  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppTone.neutral,
    this.icon,
    this.dot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: tone.fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: tone.fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: tone.fg,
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

  const AppQuantityPill({
    super.key,
    required this.value,
    this.tone,
    this.prefix,
    this.signed = false,
  });

  @override
  Widget build(BuildContext context) {
    final v = value;
    final effectiveTone = tone ??
        (v == null
            ? AppTone.neutral
            : v <= 0
                ? AppTone.danger
                : AppTone.info);
    final sign = signed && v != null && v > 0 ? '+' : '';
    final text = v == null ? '—' : '${prefix ?? ''}$sign${formatQte(v)}';

    return Container(
      constraints: const BoxConstraints(minWidth: 44),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: v == null ? AppColor.surfaceMuted : effectiveTone.bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: v == null
              ? AppColor.border
              : effectiveTone.fg.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: v == null ? AppColor.textMuted : effectiveTone.fg,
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
      hash ? '# $code' : code,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.code,
    );
  }
}
