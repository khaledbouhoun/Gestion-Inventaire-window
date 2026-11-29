import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/widgets/app_badges.dart';

/// Compact metric card. When [onTap] is set it behaves as a filter chip and
/// [selected] draws the accent border.
class AppKpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final AppTone tone;
  final String? caption;
  final VoidCallback? onTap;
  final bool selected;

  /// Full-color variant: tinted icon tile, tone-colored figure and a tone
  /// accent bar. Used where status colors carry the meaning (État Inventaire).
  final bool vivid;

  const AppKpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.tone = AppTone.primary,
    this.caption,
    this.onTap,
    this.selected = false,
    this.vivid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (vivid ? tone.bg : AppColor.surfaceMuted)
          : AppColor.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        mouseCursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: vivid
                ? Border.all(
                    color: selected ? tone.fg : tone.fg.withValues(alpha: 0.35),
                    width: selected ? 2 : 1,
                  )
                : Border.all(
                    color: selected ? AppColor.primary : AppColor.border,
                    width: selected ? 1.5 : 1,
                  ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: vivid ? tone.fg : AppColor.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                  border: vivid ? null : Border.all(color: AppColor.border),
                ),
                child: Icon(icon, size: 18, color: vivid ? Colors.white : AppColor.slate500),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.muted,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: vivid || tone == AppTone.danger || tone == AppTone.warning
                                  ? tone.fg
                                  : AppColor.textPrimary,
                              fontFeatures: AppText.tabular,
                            ),
                          ),
                        ),
                        if (caption != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              caption!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays KPI cards out in a single row that wraps to two rows on narrow
/// windows.
class AppKpiStrip extends StatelessWidget {
  final List<Widget> children;
  final double minCardWidth;
  const AppKpiStrip({super.key, required this.children, this.minCardWidth = 190});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 12.0;
        final perRow = ((c.maxWidth + gap) / (minCardWidth + gap))
            .floor()
            .clamp(1, children.length);
        final w = (c.maxWidth - gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final child in children) SizedBox(width: w, child: child)],
        );
      },
    );
  }
}
