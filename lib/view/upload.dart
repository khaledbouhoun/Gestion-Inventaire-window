import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/controllers/upload_controller.dart';
import 'package:invontaire_win/model/productimport.dart';
import 'package:invontaire_win/widgets/widgets.dart';

class Upload extends StatefulWidget {
  const Upload({super.key});

  @override
  State<Upload> createState() => _UploadState();
}

class _UploadState extends State<Upload> {
  final controller = Get.find<UploadController>();
  bool _dragging = false;
  String _filter = 'all';

  static const _columns = [
    AppColumn.fixed('ID', 140),
    AppColumn('Désignation', flex: 3, minWidth: 240),
    AppColumn.center('Qté', width: 90),
    AppColumn.center('Statut', width: 130),
    AppColumn('Détails', flex: 2, minWidth: 200),
  ];

  static const _statuses = <String, (String, AppTone, IconData)>{
    'success': ('Créé', AppTone.success, Icons.add_circle_outline_rounded),
    'updated': ('Mis à jour', AppTone.info, Icons.sync_rounded),
    'skipped': ('Ignoré', AppTone.warning, Icons.skip_next_rounded),
    'failed': ('Échec', AppTone.danger, Icons.error_outline_rounded),
  };

  void _setFilter(String f) {
    setState(() => _filter = f);
    controller.filterReasons(f);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.canvas,
      body: Column(
        children: [
          AppPageHeader(
            onBack: Get.back,
            icon: Icons.upload_file_rounded,
            title: 'Importer des articles',
            subtitle: const Text('Import CSV : création et mise à jour du catalogue'),
          ),
          Expanded(
            child: AppPageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _dropZone(),
                  const SizedBox(height: 12),
                  Obx(() => _kpis(controller.reasons.toList())),
                  const SizedBox(height: 12),
                  Expanded(child: Obx(_results)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropZone() {
    return DropTarget(
      onDragDone: (detail) {
        setState(() => _dragging = false);
        if (detail.files.isNotEmpty) {
          controller.handleDroppedFile(detail.files.first.path);
          _setFilter('all');
        }
      },
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      child: Obx(() {
        final hasFile = controller.selectedFilePath.value != null;
        final loading = controller.isLoading.value;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: _dragging ? AppColor.primarySoft : AppColor.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _dragging ? AppColor.primary : (hasFile ? AppColor.primary.withValues(alpha: 0.4) : AppColor.borderStrong),
              width: _dragging ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColor.primarySoft, borderRadius: BorderRadius.circular(10)),
                child: Icon(hasFile ? Icons.description_outlined : Icons.cloud_upload_outlined, color: AppColor.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasFile)
                      Row(
                        children: [
                          Flexible(child: Text(controller.selectedFileName.value, style: AppText.bodyStrong, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          const AppStatusBadge(label: 'Prêt', tone: AppTone.success, icon: Icons.check_rounded),
                        ],
                      )
                    else
                      const Text('Glisser-déposer le fichier CSV ici ou cliquer sur Parcourir', style: AppText.bodyStrong),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('Format attendu : ', style: AppText.muted),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(color: AppColor.neutralSoft, borderRadius: BorderRadius.circular(4)),
                          child: const Text('code, designation, qte', style: AppText.code),
                        ),
                        if (controller.statusMessage.value.isNotEmpty) ...[
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              controller.statusMessage.value,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.muted.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: loading ? null : controller.selectFile,
                icon: const Icon(Icons.folder_open_outlined, size: 17),
                label: Text(hasFile ? 'Changer' : 'Parcourir'),
              ),
              if (hasFile) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Effacer',
                  child: OutlinedButton(
                    onPressed: loading
                        ? null
                        : () {
                            controller.clearAll();
                            _setFilter('all');
                          },
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(38, 38)),
                    child: const Icon(Icons.close_rounded, size: 17),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: hasFile && !loading
                    ? () async {
                        await controller.import();
                        _setFilter('all');
                      }
                    : null,
                icon: loading
                    ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.play_arrow_rounded, size: 18),
                label: Text(loading ? 'Import en cours...' : "Lancer l'import"),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _kpis(List<Reason> reasons) {
    int count(String s) => reasons.where((r) => r.status == s).length;
    return AppKpiStrip(
      minCardWidth: 170,
      children: [
        AppKpiCard(
          icon: Icons.list_alt_rounded,
          label: 'Total',
          value: '${reasons.length}',
          selected: _filter == 'all' && reasons.isNotEmpty,
          onTap: reasons.isEmpty ? null : () => _setFilter('all'),
        ),
        for (final e in _statuses.entries)
          AppKpiCard(
            icon: e.value.$3,
            tone: e.value.$2,
            label: switch (e.key) {
              'success' => 'Créés',
              'updated' => 'Mis à jour',
              'skipped' => 'Ignorés',
              _ => 'Échecs',
            },
            value: '${count(e.key)}',
            selected: _filter == e.key,
            onTap: reasons.isEmpty ? null : () => _setFilter(_filter == e.key ? 'all' : e.key),
          ),
      ],
    );
  }

  Widget _results() {
    final rows = controller.filteredReasons.toList();
    return AppDataTable(
      columns: _columns,
      rowCount: rows.length,
      loading: controller.isLoading.value,
      empty: AppEmptyState(
        icon: Icons.table_chart_outlined,
        title: controller.reasons.isEmpty ? 'Aucun résultat pour le moment' : 'Aucune ligne pour ce filtre',
        message: controller.reasons.isEmpty ? "Sélectionnez un fichier CSV puis lancez l'import." : null,
      ),
      footer: Text(
        controller.reasons.isEmpty ? 'En attente d’import' : '${rows.length} / ${controller.reasons.length} lignes',
        style: AppText.muted,
      ),
      cellsBuilder: (context, i) {
        final r = rows[i];
        final st = _statuses[r.status];
        return [
          AppCodeChip(r.prdNo ?? '—'),
          Text(cleanDesignation(r.prdNom), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong),
          AppQuantityPill(value: r.prdQte),
          AppStatusBadge(label: st?.$1 ?? (r.status ?? '—'), tone: st?.$2 ?? AppTone.neutral, icon: st?.$3),
          Tooltip(
            message: r.reason ?? '',
            child: Text(r.reason ?? '—', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.muted),
          ),
        ];
      },
    );
  }
}
