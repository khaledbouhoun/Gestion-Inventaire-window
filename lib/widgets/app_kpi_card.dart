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

  const AppKpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.tone = AppTone.primary,
    this.caption,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tone.bg.withValues(alpha: 0.55) : AppColor.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        mouseCursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? tone.fg : AppColor.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tone.bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: tone.fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sectionLabel.copyWith(color: AppColor.slate500),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColor.textPrimary,
                              fontFeatures: AppText.tabular,
                            ),
                          ),
                        ),
                        if (caption != null) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              caption!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.muted.copyWith(fontSize: 11.5),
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
