import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/constant/color.dart';
import 'package:invontaire_win/constant/theme.dart';
import 'package:invontaire_win/controllers/invontaire_filtering_controller.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/model/invontaire.dart';
import 'package:invontaire_win/model/invontairefiltering.dart';
import 'package:invontaire_win/model/lemplacement.dart';
import 'package:invontaire_win/model/product.dart' show formatQte;
import 'package:invontaire_win/widgets/widgets.dart';

/// Comparison buckets between Pointage 1 and Pointage 2 (recount).
enum EtatFilter { tous, conforme, surstock, manquant, nonScanne }

extension on EtatFilter {
  String get label => switch (this) {
        EtatFilter.tous => 'Tous',
        EtatFilter.conforme => 'Conforme',
        EtatFilter.surstock => 'Surstock',
        EtatFilter.manquant => 'Manquant',
        EtatFilter.nonScanne => 'Non scanné',
      };
}

EtatFilter _bucket(InvontaireFiltering x) {
  if (x.invFelP1 == null || x.invFelP2 == null) return EtatFilter.nonScanne;
  final d = x.invFelP2! - x.invFelP1!;
  if (d == 0) return EtatFilter.conforme;
  return d > 0 ? EtatFilter.surstock : EtatFilter.manquant;
}

class InvontaireFilteringPage extends StatelessWidget {
  InvontaireFilteringPage({super.key});

  InvontaireFilteringController get controller => Get.find<InvontaireFilteringController>();
  ProductController get productController => Get.find<ProductController>();

  final Rx<EtatFilter> _tab = EtatFilter.tous.obs;

  static const _columns = [
    AppColumn.fixed('Code', 120),
    AppColumn('Désignation', flex: 3, minWidth: 220),
    AppColumn('Emplacement', flex: 1, minWidth: 120),
    AppColumn.numeric('Qté Stock', width: 96),
    AppColumn.numeric('Pointage 1', width: 100),
    AppColumn.numeric('Pointage 2', width: 100),
    AppColumn.center('Écart P2−P1', width: 110),
    AppColumn.center('Statut', width: 120),
    AppColumn.center('', width: 50),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() => AppPageHeader(
              icon: Icons.analytics_outlined,
              title: 'État Inventaire',
              subtitle: Text('Comparaison Pointage 1 / Pointage 2 · ${controller.invontaireFilterings.length} articles'),
              searchController: controller.searchCtrl,
              onSearchChanged: (q) {
                controller.selectedStatus.value = null;
                controller.onSearchChanged(q);
              },
              searchHint: 'Code ou désignation...',
              onRefresh: () => controller.fetchFilteringInvontaire(reset: true),
              refreshing: controller.isLoading.value,
            )),
        Expanded(
          child: AppPageBody(
            child: Obx(() {
              final all = controller.filteredListFiltering.toList();
              final counts = {for (final f in EtatFilter.values) f: 0};
              for (final x in all) {
                counts[_bucket(x)] = counts[_bucket(x)]! + 1;
              }
              counts[EtatFilter.tous] = all.length;
              final tab = _tab.value;
              final rows = tab == EtatFilter.tous ? all : all.where((x) => _bucket(x) == tab).toList();
              final stock = {
                for (final p in productController.products)
                  if (p.prdQte != null) p.prdNo: p.prdQte!,
              };

              return Column(
                children: [
                  _summary(counts),
                  const SizedBox(height: 12),
                  AppToolbar(
                    trailing: [
                      ElevatedButton.icon(
                        onPressed: all.isEmpty ? null : () => _export(context),
                        icon: const Icon(Icons.file_download_outlined, size: 17),
                        label: const Text('Exporter Excel'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColor.success),
                      ),
                    ],
                    children: [
                      AppSegmentedTabs<EtatFilter>(
                        values: EtatFilter.values,
                        selected: tab,
                        label: (f) => f.label,
                        count: (f) => counts[f]!,
                        onChanged: (f) => _tab.value = f,
                      ),
                      AppFilterDropdown<Lemplacement>(
                        icon: Icons.place_outlined,
                        label: 'Emplacement',
                        value: controller.lemplacementController.lemplacements
                            .firstWhereOrNull((e) => e.lempNo == controller.selectedLempNo.value),
                        items: controller.lemplacementController.lemplacements,
                        itemLabel: (e) => e.lempNom,
                        onChanged: (v) {
                          controller.selectedLempNo.value = v?.lempNo;
                          controller.fetchFilteringInvontaire(reset: false);
                        },
                      ),
                      if (controller.hasActiveFilters || tab != EtatFilter.tous)
                        TextButton.icon(
                          onPressed: () {
                            _tab.value = EtatFilter.tous;
                            controller.resetFilters();
                          },
                          icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                          label: const Text('Réinitialiser'),
                          style: TextButton.styleFrom(foregroundColor: AppColor.danger),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: _table(rows, stock)),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _summary(Map<EtatFilter, int> counts) {
    AppKpiCard card(EtatFilter f, IconData icon, AppTone tone) => AppKpiCard(
          icon: icon,
          tone: tone,
          label: f.label,
          value: '${counts[f]}',
          selected: _tab.value == f,
          onTap: () => _tab.value = _tab.value == f ? EtatFilter.tous : f,
        );
    return AppKpiStrip(
      minCardWidth: 170,
      children: [
        card(EtatFilter.tous, Icons.inventory_2_outlined, AppTone.primary),
        card(EtatFilter.conforme, Icons.check_circle_outline_rounded, AppTone.success),
        card(EtatFilter.surstock, Icons.trending_up_rounded, AppTone.warning),
        card(EtatFilter.manquant, Icons.trending_down_rounded, AppTone.danger),
        card(EtatFilter.nonScanne, Icons.help_outline_rounded, AppTone.neutral),
      ],
    );
  }

  Widget _table(List<InvontaireFiltering> rows, Map<String, double> stock) {
    return AppDataTable(
      columns: _columns,
      rowCount: rows.length,
      loading: controller.isLoading.value,
      empty: const AppEmptyState(
        icon: Icons.analytics_outlined,
        title: 'Aucun article dans cette vue',
        message: 'Changez d’onglet ou d’emplacement.',
      ),
      footer: Text('${rows.length} articles affichés', style: AppText.muted),
      onRowTap: (i) => _details(rows[i]),
      cellsBuilder: (context, i) {
        final x = rows[i];
        final b = _bucket(x);
        final d = b == EtatFilter.nonScanne ? null : x.invFelP2! - x.invFelP1!;
        final s = stock[x.invFelPrdNo];
        return [
          AppCodeChip(x.invFelPrdNo ?? '—'),
          Text(cleanDesignation(x.invFelPrdNom), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong),
          Text(x.invFelLempNom ?? '—', overflow: TextOverflow.ellipsis, style: AppText.body),
          Text(s == null ? '—' : formatQte(s), style: AppText.number.copyWith(color: s == null ? AppColor.textMuted : null)),
          AppQuantityPill(value: x.invFelP1, tone: AppTone.primary),
          AppQuantityPill(value: x.invFelP2, tone: AppTone.info),
          d == null
              ? const AppStatusBadge(label: '—')
              : AppStatusBadge(
                  label: d == 0 ? '0' : '${d > 0 ? '+' : ''}${formatQte(d)}',
                  tone: _tone(b),
                ),
          AppStatusBadge(label: b.label, tone: _tone(b), dot: true),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColor.textMuted),
        ];
      },
    );
  }

  static AppTone _tone(EtatFilter b) => switch (b) {
        EtatFilter.conforme => AppTone.success,
        EtatFilter.surstock => AppTone.warning,
        EtatFilter.manquant => AppTone.danger,
        _ => AppTone.neutral,
      };

  void _details(InvontaireFiltering x) {
    Widget list(String title, List<Invontaire>? items, AppTone tone) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColor.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: AppColor.surfaceMuted,
                  child: Text(title.toUpperCase(), style: AppText.tableHeader),
                ),
                if (items == null || items.isEmpty)
                  const Padding(padding: EdgeInsets.all(12), child: Text('Non scanné', style: AppText.muted))
                else
                  for (final it in items)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColor.border))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.invUsrNom ?? '—', style: AppText.bodyStrong),
                                Text('${it.invExp ?? ''} · ${formatDateTime(it.invDate)}', style: AppText.muted),
                              ],
                            ),
                          ),
                          AppQuantityPill(value: it.invQte, tone: tone),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        );

    Get.dialog(AppDialog(
      title: cleanDesignation(x.invFelPrdNom),
      subtitle: '# ${x.invFelPrdNo ?? ''} · ${x.invFelLempNom ?? ''}',
      icon: Icons.analytics_outlined,
      width: 640,
      actions: [OutlinedButton(onPressed: Get.back, child: const Text('Fermer'))],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          list('Pointage 1', x.invFelListInvP1, AppTone.primary),
          const SizedBox(width: 12),
          list('Pointage 2', x.invFelListInvP2, AppTone.info),
        ],
      ),
    ));
  }

  Future<void> _export(BuildContext context) {
    final lemp = controller.lemplacementController.lemplacements
        .firstWhereOrNull((x) => x.lempNo == controller.selectedLempNo.value)
        ?.lempNom;
    return runExcelExport(
      context,
      defaultFileName: 'etat_inventaire${lemp == null ? '' : '_$lemp'}_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      export: (path) => controller.exportFilteredToExcel(savePath: path),
    );
  }
}
