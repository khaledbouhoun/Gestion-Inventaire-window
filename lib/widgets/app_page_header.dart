import 'package:invontaire_win/model/product.dart' show fmtNum;
import 'package:flutter/material.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';

/// Compact page header bar: icon + title/subtitle on the left, optional
/// search field, refresh button and primary action(s) on the right.
class AppPageHeader extends StatelessWidget {
  final String title;
  final Widget? subtitle;
  final IconData? icon;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onSearchCleared;
  final String searchHint;
  final double searchWidth;
  final VoidCallback? onRefresh;
  final bool refreshing;
  final List<Widget> actions;
  final VoidCallback? onBack;

  /// Shared height for the header search field and refresh button.
  static const double controlHeight = 40;

  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onSearchCleared,
    this.searchHint = 'Rechercher',
    this.searchWidth = 420,
    this.onRefresh,
    this.refreshing = false,
    this.actions = const [],
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: const BoxDecoration(
        color: AppColor.surface,
        border: Border(bottom: BorderSide(color: AppColor.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            IconButton(onPressed: onBack, tooltip: 'Retour', icon: const Icon(Icons.arrow_back_rounded, size: 20)),
            const SizedBox(width: 4),
          ],
          if (icon != null) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColor.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColor.border),
              ),
              child: Icon(icon, size: 18, color: AppColor.slate500),
            ),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppText.pageTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  DefaultTextStyle(
                    style: AppText.pageSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: subtitle!,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Spacer(),
          // TextField(
          //   controller: searchController,
          //   onChanged: onSearchChanged,
          //   onSubmitted: onSearchSubmitted,
          //   style: AppText.body,
          //   decoration: InputDecoration(
          //     hintText: searchHint,
          //     prefixIcon: const Icon(Icons.search_rounded, size: 20),
          //     prefixIconConstraints: const BoxConstraints(minWidth: 42),
          //     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          //     suffixIcon: searchController == null || searchController!.text.isEmpty
          //         ? null
          //         : IconButton(
          //             tooltip: 'Effacer',
          //             icon: const Icon(Icons.close_rounded, size: 16),
          //             onPressed: () {
          //               searchController!.clear();
          //               if (onSearchCleared != null) {
          //                 onSearchCleared!();
          //               } else {
          //                 onSearchChanged?.call('');
          //               }
          //             },
          //           ),
          //   ),
          // ),
          if (searchController != null)
            Flexible(
              flex: 0,
              child: SizedBox(
                width: searchWidth,
                child: AppSearchField(
                  controller: searchController!,
                  hint: searchHint,
                  onChanged: onSearchChanged,
                  onSubmitted: onSearchSubmitted,
                  onCleared: onSearchCleared,
                ),
              ),
            ),
          if (onRefresh != null) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: 'Actualiser',
              child: OutlinedButton(
                onPressed: refreshing ? null : onRefresh,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size.square(controlHeight),
                  fixedSize: const Size.square(controlHeight),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: refreshing
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded, size: 18),
              ),
            ),
          ],
          for (final a in actions) ...[const SizedBox(width: 8), a],
        ],
      ),
    );
  }
}

/// Dense search input with a clear button.
class AppSearchField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCleared;

  const AppSearchField({
    super.key,
    required this.controller,
    this.hint = 'Rechercher',
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppPageHeader.controlHeight,
      child: TextField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: AppText.body,
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        minLines: null,
        decoration: InputDecoration(
          hintText: widget.hint,
          isDense: true,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: AppPageHeader.controlHeight),
          suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: AppPageHeader.controlHeight),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Effacer',
                  icon: const Icon(Icons.close_rounded, size: 16),
                  onPressed: () {
                    widget.controller.clear();
                    if (widget.onCleared != null) {
                      widget.onCleared!();
                    } else {
                      widget.onChanged?.call('');
                    }
                  },
                ),
        ),
      ),
    );
  }
}

/// Horizontal filter toolbar container (sits under the page header).
class AppToolbar extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> trailing;
  const AppToolbar({super.key, required this.children, this.trailing = const []});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: children),
          ),
          for (final t in trailing) ...[const SizedBox(width: 8), t],
        ],
      ),
    );
  }
}

/// Compact nullable dropdown for toolbars. `null` maps to [allLabel].
class AppFilterDropdown<T> extends StatelessWidget {
  final IconData icon;
  final String label;
  final String allLabel;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final double width;

  const AppFilterDropdown({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.allLabel = 'Tous',
    this.width = 190,
  });

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    final lead = Icon(icon, size: 16, color: active ? AppColor.primary : AppColor.textMuted);
    Widget withIcon(Widget child) => Row(
      children: [
        lead,
        const SizedBox(width: 8),
        Expanded(child: child),
      ],
    );
    return Container(
      width: width,
      height: 44,
      decoration: BoxDecoration(
        color: active ? AppColor.primarySoft : AppColor.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: active ? AppColor.primary.withValues(alpha: 0.5) : AppColor.border),
      ),
      // The dropdown fills the whole box so any click inside it opens the
      // menu, not only a click on the text.
      child: DropdownButtonHideUnderline(
        child: SizedBox.expand(
          child: DropdownButton<T?>(
            value: value,
            isExpanded: true,
            isDense: true,
            padding: const EdgeInsets.only(left: 12, right: 4),
            borderRadius: BorderRadius.circular(8),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            style: AppText.body,
            hint: withIcon(Text(label, style: AppText.muted.copyWith(fontSize: 13), overflow: TextOverflow.ellipsis)),
            selectedItemBuilder: (_) => [
              withIcon(
                Text(
                  '$label : $allLabel',
                  style: AppText.muted.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              for (final it in items) withIcon(Text(itemLabel(it), overflow: TextOverflow.ellipsis)),
            ],
            items: [
              DropdownMenuItem<T?>(
                value: null,
                child: Text('$label : $allLabel', style: AppText.muted.copyWith(fontSize: 13)),
              ),
              for (final it in items)
                DropdownMenuItem<T?>(
                  value: it,
                  child: Text(itemLabel(it), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

/// Toolbar button showing a date (or a placeholder) with a clear affordance.
class AppDateChip extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const AppDateChip({super.key, required this.label, required this.value, required this.onTap, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    final text = active
        ? '${value!.day.toString().padLeft(2, '0')}/${value!.month.toString().padLeft(2, '0')}/${value!.year}'
        : label;
    return Material(
      color: active ? AppColor.primarySoft : AppColor.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: active ? AppColor.primary.withValues(alpha: 0.5) : AppColor.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today_rounded, size: 16, color: active ? AppColor.primary : AppColor.textMuted),
              const SizedBox(width: 8),
              Text(
                text,
                style: active
                    ? AppText.body.copyWith(fontFeatures: AppText.tabular)
                    : AppText.muted.copyWith(fontSize: 13),
              ),
              if (active) ...[
                const SizedBox(width: 4),
                InkWell(
                  onTap: onClear,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(padding: EdgeInsets.all(2), child: Icon(Icons.close_rounded, size: 14)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Segmented tab bar with optional counters.
class AppSegmentedTabs<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final int Function(T)? count;
  final ValueChanged<T> onChanged;

  const AppSegmentedTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColor.neutralSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in values)
            _Segment(label: label(v), count: count?.call(v), selected: v == selected, onTap: () => onChanged(v)),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  const _Segment({required this.label, required this.count, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColor.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: selected
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColor.border),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  color: selected ? AppColor.textPrimary : AppColor.slate500,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text(
                  fmtNum(count ?? 0),
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? AppColor.textSecondary : AppColor.textMuted,
                    fontFeatures: AppText.tabular,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
