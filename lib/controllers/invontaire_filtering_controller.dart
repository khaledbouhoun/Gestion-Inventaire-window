import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:excel/excel.dart';
import 'package:collection/collection.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';
import 'package:invontaire_win/functions/excel_export.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/model/invontaire.dart';
import 'package:invontaire_win/model/invontairefiltering.dart';

class Status {
  final int id;
  final String name;
  final Color color;
  Status({required this.id, required this.name, required this.color});
}

/// Comparison buckets between Pointage 1 and Pointage 2 (recount).
enum EtatFilter { tous, conforme, surstock, manquant, nonScanne }

extension EtatFilterLabel on EtatFilter {
  String get label => switch (this) {
    EtatFilter.tous => 'Tous',
    EtatFilter.conforme => 'Conforme',
    EtatFilter.surstock => 'Surstock',
    EtatFilter.manquant => 'Manquant',
    EtatFilter.nonScanne => 'Non scanné',
  };
}

EtatFilter etatBucket(InvontaireFiltering x) {
  if (x.invFelP1 == null || x.invFelP2 == null) return EtatFilter.nonScanne;
  final d = x.invFelP2! - x.invFelP1!;
  if (d == 0) return EtatFilter.conforme;
  return d > 0 ? EtatFilter.surstock : EtatFilter.manquant;
}

/// État Inventaire. Owns its own raw data, search and filters: it never reads
/// or mutates [InvontaireController] state, so the two pages stay independent.
class InvontaireFilteringController extends GetxController {
  // Dependencies
  final crud = Get.find<Crud>();
  final userController = Get.find<UserController>();
  final lemplacementController = Get.find<LemplacementController>();
  final pointageController = Get.find<PointageController>();

  // State
  var isLoading = false.obs;
  var invontaireFilterings = <InvontaireFiltering>[].obs;
  var filteredListFiltering = <InvontaireFiltering>[].obs;

  // Selection (row keys). Cleared on resetFilters (also called on page switch).
  final selected = <String>{}.obs;
  static String keyOf(InvontaireFiltering x) => '${x.invFelPrdNo}_${x.invFelLempNo}';
  List<InvontaireFiltering> get selectedItems =>
      filteredListFiltering.where((x) => selected.contains(keyOf(x))).toList();

  /// Raw counting lines fetched for this page only.
  final _rawLines = <Invontaire>[];

  /// Rows of [filteredListFiltering] grouped by comparison bucket, and their
  /// counts. Recomputed once per filter pass instead of on every rebuild.
  final Map<EtatFilter, List<InvontaireFiltering>> _byEtat = {
    for (final f in EtatFilter.values) f: <InvontaireFiltering>[],
  };
  Map<EtatFilter, int> etatCounts = {for (final f in EtatFilter.values) f: 0};

  List<InvontaireFiltering> rowsFor(EtatFilter f) => f == EtatFilter.tous ? filteredListFiltering : _byEtat[f]!;

  /// Active comparison tab (Tous / Conforme / ...).
  final tab = EtatFilter.tous.obs;

  // Filters
  final searchCtrl = TextEditingController();
  var selectedLempNo = Rxn<int>();
  var selectedStatus = Rxn<int>();
  var selectedUsrNo = Rxn<int>();
  var selectedPntgNo = Rxn<int>();
  var dateFrom = Rxn<DateTime>();
  var dateTo = Rxn<DateTime>();
  var statusList = <Status>[
    Status(id: 0, name: 'null', color: Colors.black),
    Status(id: 1, name: 'Différent de zéro', color: Colors.red),
    Status(id: 2, name: 'Égal à zéro', color: Colors.green),
  ].obs;

  bool get hasActiveFilters =>
      selectedLempNo.value != null ||
      selectedStatus.value != null ||
      selectedUsrNo.value != null ||
      selectedPntgNo.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      tab.value != EtatFilter.tous;

  @override
  void onInit() {
    super.onInit();
    fetchFilteringInvontaire(reset: true);
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    super.onClose();
  }

  // ----------------------------
  // Search & Filters
  // ----------------------------
  void onSearchChanged(String _) => _filterLocalData();

  void resetFilters() {
    selected.clear();
    searchCtrl.clear();
    selectedLempNo.value = null;
    selectedStatus.value = null;
    selectedUsrNo.value = null;
    selectedPntgNo.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    tab.value = EtatFilter.tous;
    fetchFilteringInvontaire(reset: true);
  }

  void _filterLocalData() {
    var query = searchCtrl.text;
    // Step 1: Apply status filter
    List<InvontaireFiltering> filteredList = invontaireFilterings;
    if (selectedStatus.value != null) {
      filteredList = invontaireFilterings.where((x) {
        switch (selectedStatus.value) {
          case 0: // null diff
            return x.invFelDiff == null;
          case 1: // diff > 0
            return (x.invFelDiff ?? 0) > 0;
          case 2: // diff == 0
            return x.invFelDiff == 0;
          default:
            return true;
        }
      }).toList();
    }
    query = query.trim().toLowerCase();

    // Step 2: Apply search filter
    if (query.isNotEmpty) {
      final parts = query.split(' ').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();

      // Search inside the status-filtered list, not the full list.
      filteredList = filteredList.where((item) {
        final text = '${item.invFelPrdNo ?? ''} ${item.invFelPrdNom ?? ''}'.toLowerCase();
        return parts.length > 1 ? parts.every(text.contains) : text.contains(query);
      }).toList();
    }

    // Step 3: Bucket once (used by tabs/counters in the view)
    for (final l in _byEtat.values) {
      l.clear();
    }
    for (final x in filteredList) {
      _byEtat[etatBucket(x)]!.add(x);
    }
    etatCounts = {for (final f in EtatFilter.values) f: _byEtat[f]!.length, EtatFilter.tous: filteredList.length};

    // Step 4: Assign filtered list (triggers the Obx rebuild)
    filteredListFiltering.assignAll(filteredList);
  }

  // ----------------------------
  // Fetch & Filter Data
  // ----------------------------
  Future<void> fetchFilteringInvontaire({bool reset = false}) async {
    print("Fetching filtering invontaire controller... Reset: $reset");
    isLoading.value = true;
    try {
      // Fetch this page's own copy of the counting lines (no shared filters).
      if (reset || _rawLines.isEmpty) {
        final res = await crud.get(AppLink.invontaire);
        if (res.statusCode == 200) {
          _rawLines
            ..clear()
            ..addAll((res.body as List).map((x) => Invontaire.fromJson(x)));
        }
      }

      // Filter counting lines by emplacement, user, pointage and date range
      // (all local, this page's own state only).
      final from = dateFrom.value;
      final to = dateTo.value == null
          ? null
          : DateTime(
              dateTo.value!.year,
              dateTo.value!.month,
              dateTo.value!.day,
            ).add(const Duration(days: 1)); // inclusive end day
      final filtered = _rawLines.where((x) {
        if (selectedLempNo.value != null && x.invLempNo != selectedLempNo.value) return false;
        if (selectedUsrNo.value != null && x.invUsrNo != selectedUsrNo.value) return false;
        if (selectedPntgNo.value != null && x.invPntgNo != selectedPntgNo.value) return false;
        if (from != null && (x.invDate == null || x.invDate!.isBefore(from))) return false;
        if (to != null && (x.invDate == null || !x.invDate!.isBefore(to))) return false;
        return true;
      });

      // Group by product number
      final grouped = groupBy(filtered, (Invontaire x) => x.invPrdNo ?? "_");

      // Convert to InvontaireFiltering
      invontaireFilterings.value = grouped.values.map((list) => InvontaireFiltering.fromInvontaires(list)).toList()
        ..sort(InvontaireFiltering.newestFirst);

      _filterLocalData();
    } catch (e) {
      print("Failed to fetch Invontaire: $e");
      // Never leave the previous results on screen after a failed filter pass.
      invontaireFilterings.clear();
      _filterLocalData();
    } finally {
      isLoading.value = false;
    }
  }

  // ----------------------------
  // Excel Export
  // ----------------------------
  /// Exports [items] when given and non-empty, otherwise the filtered list.
  Future<String?> exportFilteredToExcel({String? savePath, List<InvontaireFiltering>? items}) async {
    final rows = items != null && items.isNotEmpty ? items : filteredListFiltering.toList();
    if (rows.isEmpty) return null;

    const t = ExportType.etat;
    final settings = Get.find<SettingsController>();
    final stock = Get.find<ProductController>().stockByPrdNo;
    CellValue num(double? v) => v == null ? TextCellValue('') : DoubleCellValue(v);
    double? ecart(InvontaireFiltering x) => x.invFelP1 == null || x.invFelP2 == null ? null : x.invFelP2! - x.invFelP1!;

    final columns = <ExcelColumn<InvontaireFiltering>>[
      ExcelColumn('code', headerFor(t, 'code'), 15, (x) => TextCellValue(x.invFelPrdNo ?? '')),
      ExcelColumn('designation', headerFor(t, 'designation'), 60, (x) => TextCellValue(formatQty(x) ?? '')),
      ExcelColumn('emplacement', headerFor(t, 'emplacement'), 20, (x) => TextCellValue(x.invFelLempNom ?? '')),
      ExcelColumn('qte_stock', headerFor(t, 'qte_stock'), 12, (x) => num(stock[x.invFelPrdNo])),
      ExcelColumn('pointage1', headerFor(t, 'pointage1'), 12, (x) => num(x.invFelP1)),
      ExcelColumn('pointage2', headerFor(t, 'pointage2'), 12, (x) => num(x.invFelP2)),
      ExcelColumn('ecart', headerFor(t, 'ecart'), 14, (x) => num(ecart(x))),
      ExcelColumn('statut', headerFor(t, 'statut'), 14, (x) => TextCellValue(etatBucket(x).label)),
    ];

    return writeSingleSheetExcel<InvontaireFiltering>(
      sheetName: settings.sheetName(t),
      columns: columns,
      enabledKeys: settings.enabledColumns(t),
      rows: rows,
      path: savePath?.isNotEmpty == true ? savePath! : await _autoGenerateExportPath(),
    );
  }

  Future<String> _autoGenerateExportPath() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final lempName = selectedLempNo.value != null
        ? "_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}"
        : '';
    return tempExportPath(
      Get.find<SettingsController>().exportFileName(ExportType.etat, "etat_inventaire${lempName}_$timestamp.xlsx"),
    );
  }

  // ----------------------------
  // Helpers
  // ----------------------------

  String? formatQty(InvontaireFiltering item) {
    final regex = RegExp(r'/\s*Qte\s*[:=]?\s*(\d+)\s*$', caseSensitive: false);
    final name = item.invFelPrdNom ?? '';
    return regex.hasMatch(name) ? name.replaceAll(regex, '').trim() : name;
  }

  String formatDate(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}
