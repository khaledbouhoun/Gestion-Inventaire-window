import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/class/inventory_line_action.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/product_controller.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/functions/app_snackbar.dart';
import 'package:invontaire_win/functions/excel_export.dart';
import 'package:invontaire_win/model/invontaire.dart';

class InvontaireController extends GetxController {
  // Dependencies
  final Crud crud = Get.find();
  final UserController userController = Get.find();
  final LemplacementController lemplacementController = Get.find();
  final PointageController pointageController = Get.find();

  // State
  var isLoading = false.obs;
  var invontaires = <Invontaire>[].obs;
  var filteredList = <Invontaire>[].obs;

  // Selection (row keys). Cleared on resetFilters (also called on page switch).
  final selected = <String>{}.obs;
  static String keyOf(Invontaire x) => '${x.invNo}_${x.invPrdNo}_${x.invPntgNo}';
  List<Invontaire> get selectedItems => filteredList.where((x) => selected.contains(keyOf(x))).toList();

  // Deleted lines view (administrators): GET /invontaies?deleted=1
  var showDeleted = false.obs;
  var deletedLines = <Invontaire>[].obs;
  var isLoadingDeleted = false.obs;

  /// Line currently being corrected, deleted or restored (disables its buttons).
  var busyInvNo = Rxn<int>();

  // Filters
  final searchCtrl = TextEditingController();
  var selectedLempNo = Rxn<int>();
  var selectedUsrNo = Rxn<int>();
  var selectedPntgNo = Rxn<int>();
  var dateFrom = Rxn<DateTime>();
  var dateTo = Rxn<DateTime>();

  bool get hasActiveFilters =>
      selectedLempNo.value != null ||
      selectedUsrNo.value != null ||
      selectedPntgNo.value != null ||
      dateFrom.value != null ||
      dateTo.value != null;

  @override
  void onInit() {
    super.onInit();
    resetFilters();
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    super.onClose();
  }

  // ------------------------------------------------------------
  // Search & Filters
  // ------------------------------------------------------------
  void onSearchChanged(String _) {
    _filterLocalData();
  }

  void resetFilters() async {
    selected.clear();
    searchCtrl.clear();
    selectedUsrNo.value = null;
    selectedLempNo.value = null;
    selectedPntgNo.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    await fetchInvontaire(reset: true);
  }

  void _filterLocalData() {
    final q = searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      filteredList.assignAll(invontaires);
      return;
    }

    final parts = q.split(' ').where((p) => p.isNotEmpty).toList();

    filteredList.assignAll(
      invontaires.where((item) {
        final text = '${item.invPrdNo ?? ''} ${item.invPrdNom ?? ''}'.toLowerCase();

        return parts.length > 1 ? parts.every(text.contains) : text.contains(q);
      }),
    );
  }

  // ------------------------------------------------------------
  // Fetch Data
  // ------------------------------------------------------------
  // ------------------------------------------------------------
  // Fetch Data
  // ------------------------------------------------------------
  Future<void> fetchInvontaire({bool reset = false}) async {
    print("Fetching invontaire... Reset: $reset");
    try {
      isLoading.value = true;

      final query = <String, String>{};
      if (selectedLempNo.value != null) {
        query['lemp_no'] = '${selectedLempNo.value}';
      }
      if (selectedUsrNo.value != null) {
        query['usr_no'] = '${selectedUsrNo.value}';
      }
      if (selectedPntgNo.value != null) {
        query['pntg_no'] = '${selectedPntgNo.value}';
      }
      if (dateFrom.value != null) {
        query['date_from'] = _formatDate(dateFrom.value!);
      }
      if (dateTo.value != null) {
        query['date_to'] = _formatDate(dateTo.value!);
      }

      final uri = Uri.parse(AppLink.invontaire).replace(queryParameters: query);
      final res = await crud.get(uri.toString());

      // No match (empty list, non-200 or non-list body) => empty list,
      // never the previous results.
      final body = res.body;
      invontaires.assignAll(
        res.statusCode == 200 && body is List
            ? (body.map((x) => Invontaire.fromJson(x)).toList()..sort(Invontaire.newestFirst))
            : const <Invontaire>[],
      );
      _filterLocalData();
    } catch (e) {
      print("Error fetching invontaire: $e");
      invontaires.clear();
      _filterLocalData();
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------------------------------------------------
  // Administrator actions: correct, delete, restore
  // ------------------------------------------------------------
  // Every call sends base_rev: the server refuses (409) if the agent's phone
  // changed the line since the list was loaded, so a correction never
  // overwrites a newer count without the administrator seeing it.

  /// Sets a new expression on [line]. Returns true when the server accepted it.
  Future<bool> correctLine(Invontaire line, String expression) async {
    return _lineAction(
      line,
      InventoryLineAction.correct,
      () => crud.post('${AppLink.invontaire}/${line.invNo}', {'inv_exp': expression.trim(), 'base_rev': line.invRev}),
      'Ligne corrigée',
    );
  }

  Future<bool> deleteLine(Invontaire line) {
    return _lineAction(
      line,
      InventoryLineAction.delete,
      () => crud.delete('${AppLink.invontaire}/${line.invNo}?base_rev=${line.invRev}'),
      'Ligne supprimée (restaurable depuis « Lignes supprimées »)',
    );
  }

  Future<bool> restoreLine(Invontaire line) {
    return _lineAction(
      line,
      InventoryLineAction.restore,
      () => crud.post('${AppLink.invontaire}/${line.invNo}/restore', {}),
      'Ligne restaurée',
    );
  }

  Future<bool> _lineAction(
    Invontaire line,
    InventoryLineAction action,
    Future<Response> Function() call,
    String success,
  ) async {
    if (line.invNo == null || busyInvNo.value != null) return false;
    busyInvNo.value = line.invNo;
    var ok = false;
    try {
      final res = await call();
      final status = res.statusCode ?? 0;
      ok = status == 200;
      if (ok) {
        showAppSnackbar('Inventaire', success);
      } else {
        showAppSnackbar('Inventaire', inventoryLineRefusalMessage(action, status, res.body),
            backgroundColor: Colors.red.shade700, duration: const Duration(seconds: 6));
      }
    } catch (e) {
      showAppSnackbar('Inventaire', 'Erreur réseau : $e', backgroundColor: Colors.red.shade700);
    } finally {
      busyInvNo.value = null;
    }
    // Success or refusal (e.g. the line changed meanwhile): show the server's current state.
    await fetchInvontaire();
    if (showDeleted.value || action == InventoryLineAction.delete) await fetchDeletedLines();
    return ok;
  }

  Future<void> fetchDeletedLines() async {
    try {
      isLoadingDeleted.value = true;
      final res = await crud.get('${AppLink.invontaire}?deleted=1');
      final body = res.body;
      deletedLines.assignAll(
        res.statusCode == 200 && body is List ? body.map((x) => Invontaire.fromJson(x)) : const <Invontaire>[],
      );
    } catch (e) {
      print("Error fetching deleted lines: $e");
      deletedLines.clear();
    } finally {
      isLoadingDeleted.value = false;
    }
  }

  void toggleDeleted() {
    showDeleted.value = !showDeleted.value;
    if (showDeleted.value) fetchDeletedLines();
  }

  // ------------------------------------------------------------
  // Excel Export
  // ------------------------------------------------------------
  /// Exports [items] when given and non-empty, otherwise the filtered list.
  Future<String?> exportFilteredToExcel({String? savePath, List<Invontaire>? items}) async {
    final rows = items != null && items.isNotEmpty ? items : filteredList.toList();
    if (rows.isEmpty) return null;

    const t = ExportType.inventaire;
    final settings = Get.find<SettingsController>();
    final stock = Get.find<ProductController>().stockByPrdNo;
    double? gap(Invontaire x) {
      final s = stock[x.invPrdNo];
      return s == null || x.invQte == null ? null : x.invQte! - s;
    }

    CellValue num(double? v) => v == null ? TextCellValue('') : DoubleCellValue(v);
    final columns = <ExcelColumn<Invontaire>>[
      ExcelColumn('code', headerFor(t, 'code'), 15, (x) => TextCellValue(x.invPrdNo ?? '')),
      ExcelColumn('designation', headerFor(t, 'designation'), 60, (x) => TextCellValue(_formatQty(x) ?? '')),
      ExcelColumn('qte_stock', headerFor(t, 'qte_stock'), 12, (x) => num(stock[x.invPrdNo])),
      ExcelColumn('qte_inventaire', headerFor(t, 'qte_inventaire'), 14, (x) => num(x.invQte)),
      ExcelColumn('ecart', headerFor(t, 'ecart'), 10, (x) => num(gap(x))),
      ExcelColumn('emplacement', headerFor(t, 'emplacement'), 20, (x) => TextCellValue(x.invLempNom ?? '')),
      ExcelColumn('pointage', headerFor(t, 'pointage'), 14, (x) => TextCellValue(x.invPntgNom ?? '')),
      ExcelColumn('utilisateur', headerFor(t, 'utilisateur'), 16, (x) => TextCellValue(x.invUsrNom ?? '')),
      ExcelColumn('expression', headerFor(t, 'expression'), 20, (x) => TextCellValue(x.invExp ?? '')),
      ExcelColumn(
        'date',
        headerFor(t, 'date'),
        18,
        (x) => TextCellValue(x.invDate == null ? '' : DateFormat('yyyy-MM-dd HH:mm').format(x.invDate!)),
      ),
    ];

    return writeSingleSheetExcel<Invontaire>(
      sheetName: settings.sheetName(t),
      columns: columns,
      enabledKeys: settings.enabledColumns(t),
      rows: rows,
      path: savePath?.isNotEmpty == true ? savePath! : await _autoGenerateExportPath(),
    );
  }

  Future<String> _autoGenerateExportPath() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    final user = selectedUsrNo.value != null
        ? userController.users.firstWhere((x) => x.usrNo == selectedUsrNo.value).usrNom
        : '';

    final lemp = selectedLempNo.value != null
        ? "_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}"
        : '';

    final fileName = Get.find<SettingsController>().exportFileName(
      ExportType.inventaire,
      "inventaire$user${lemp}_$timestamp.xlsx",
    );
    return tempExportPath(fileName);
  }

  // ------------------------------------------------------------
  // Helpers: Formatting & UI
  // ------------------------------------------------------------
  String? _formatQty(Invontaire item) {
    final name = item.invPrdNom ?? '';
    final regex = RegExp(r'/\s*Qte\s*[:=]?\s*(\d+)\s*$', caseSensitive: false);

    return regex.hasMatch(name) ? name.replaceAll(regex, '').trim() : name;
  }

  String _formatDate(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}
