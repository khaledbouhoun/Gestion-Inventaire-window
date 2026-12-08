import 'package:invontaire_win/model/product.dart' show fmtNum;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';
import 'package:invontaire_win/widgets/widgets.dart';

/// Paramètres: Excel export layout per page and CSV import column names.
/// Every change is saved immediately.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  SettingsController get c => Get.find<SettingsController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppPageHeader(
          icon: Icons.settings_outlined,
          title: 'Paramètres',
          subtitle: Text('Personnalisation des exports Excel et de l’import CSV · enregistré automatiquement'),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const _SectionTitle(
                icon: Icons.file_download_outlined,
                title: 'Export Excel',
                subtitle: 'Nom de la feuille, colonnes incluses et préfixe du fichier, pour chaque page',
              ),
              const SizedBox(height: 12),
              for (final t in ExportType.values) ...[
                _ExportCard(type: t, c: c),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              const _SectionTitle(
                icon: Icons.upload_file_rounded,
                title: 'Import CSV',
                subtitle: 'Nom des colonnes du fichier CSV lues pour chaque champ (insensible à la casse)',
              ),
              const SizedBox(height: 12),
              _ImportCard(c: c),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _SectionTitle({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: AppColor.primary, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            Text(subtitle, style: AppText.muted),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.border),
      ),
      child: child,
    );
  }
}

/// Text field that saves on every change and keeps its own controller so
/// typing is not interrupted by rebuilds.
class _SettingField extends StatefulWidget {
  final String label;
  final String value;
  final String? hint;
  final ValueChanged<String> onChanged;
  const _SettingField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  @override
  State<_SettingField> createState() => _SettingFieldState();
}

class _SettingFieldState extends State<_SettingField> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant _SettingField old) {
    super.didUpdateWidget(old);
    // External reset (e.g. "Rétablir") → sync the text.
    if (widget.value != _ctrl.text) _ctrl.text = widget.value;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: AppText.muted),
          const SizedBox(height: 4),
          TextField(
            controller: _ctrl,
            style: AppText.body,
            decoration: InputDecoration(hintText: widget.hint),
            onChanged: widget.onChanged,
          ),
        ],
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  final ExportType type;
  final SettingsController c;
  const _ExportCard({required this.type, required this.c});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Obx(() {
        final sheet = c.sheetNames[type] ?? type.defaultSheetName;
        final prefix = c.filePrefixes[type] ?? '';
        final enabled = c.enabledColumns(type);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(type.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(width: 8),
                AppStatusBadge(label: '${fmtNum(enabled.length)}/${fmtNum(type.columns.length)} colonnes', tone: AppTone.primary),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => c.resetExport(type),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text('Rétablir'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _SettingField(
                  label: 'Nom de la feuille',
                  value: sheet,
                  hint: type.defaultSheetName,
                  onChanged: (v) => c.setSheetName(type, v),
                ),
                _SettingField(
                  label: 'Préfixe du fichier (optionnel)',
                  value: prefix,
                  hint: 'ex. SOFTEL',
                  onChanged: (v) => c.setFilePrefix(type, v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Colonnes incluses', style: AppText.muted),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final col in type.columns)
                  FilterChip(
                    label: Text(col.label),
                    selected: c.isColumnEnabled(type, col.key),
                    showCheckmark: true,
                    selectedColor: AppColor.primarySoft,
                    checkmarkColor: AppColor.primaryDark,
                    side: BorderSide(
                      color: c.isColumnEnabled(type, col.key) ? AppColor.primary : AppColor.border,
                    ),
                    onSelected: (v) => c.setColumnEnabled(type, col.key, v),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Aperçu : ${c.exportFileName(type, '${type.id}_….xlsx')} · feuille « ${c.sheetName(type)} »',
              style: AppText.muted,
            ),
          ],
        );
      }),
    );
  }
}

class _ImportCard extends StatelessWidget {
  final SettingsController c;
  const _ImportCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Obx(() {
        final code = c.codeColumn.value;
        final des = c.designationColumn.value;
        final qte = c.qteColumn.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Correspondance des colonnes', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton.icon(
                  onPressed: c.resetImport,
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text('Rétablir'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                _SettingField(
                  label: 'Code (prd_no)',
                  value: code,
                  hint: SettingsController.defaultCodeColumn,
                  onChanged: (v) => c.setImportColumns(code: v),
                ),
                _SettingField(
                  label: 'Désignation (prd_nom)',
                  value: des,
                  hint: SettingsController.defaultDesignationColumn,
                  onChanged: (v) => c.setImportColumns(designation: v),
                ),
                _SettingField(
                  label: 'Quantité (prd_qte)',
                  value: qte,
                  hint: SettingsController.defaultQteColumn,
                  onChanged: (v) => c.setImportColumns(qte: v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('En-tête CSV attendu : ', style: AppText.muted),
                Text('$code;$des;$qte', style: AppText.code),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Les colonnes peuvent aussi être choisies sur la page d’import après la sélection du fichier.',
              style: AppText.muted,
            ),
          ],
        );
      }),
    );
  }
}
