import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/widgets/app_badges.dart';

/// Standard modal shell: header (icon + title + close), body, action bar.
class AppDialog extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final AppTone tone;
  final Widget child;
  final List<Widget> actions;
  final double width;

  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.icon = Icons.edit_note_rounded,
    this.tone = AppTone.primary,
    this.actions = const [],
    this.width = 460,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: tone == AppTone.primary ? AppColor.primary : tone.fg, borderRadius: BorderRadius.circular(8)),
                    child: Icon(icon, size: 18, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColor.textPrimary)),
                        if (subtitle != null) Text(subtitle!, style: AppText.muted),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
            const Divider(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: child,
              ),
            ),
            if (actions.isNotEmpty) ...[
              const Divider(),
              Container(
                color: AppColor.surfaceMuted,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Delete confirmation. Resolves to `true` when the user confirms.
  static Future<bool> confirmDelete({
    required String title,
    required String message,
    String confirmLabel = 'Supprimer',
  }) async {
    final res = await Get.dialog<bool>(
      AppDialog(
        title: title,
        icon: Icons.delete_outline_rounded,
        tone: AppTone.danger,
        width: 420,
        actions: [
          OutlinedButton(onPressed: () => Get.back(result: false), child: const Text('Annuler')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColor.danger),
            onPressed: () => Get.back(result: true),
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            label: Text(confirmLabel),
          ),
        ],
        child: Text(message, style: AppText.body.copyWith(height: 1.45)),
      ),
    );
    return res ?? false;
  }
}

/// Labelled form field row used inside [AppDialog].
class AppFormField extends StatelessWidget {
  final String label;
  final Widget child;
  const AppFormField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.bodyStrong.copyWith(fontSize: 12.5, color: AppColor.slate700)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
