import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:excel/excel.dart';

import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/invontaire_controller.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/model/invontaire.dart';
import 'package:invontaire_win/model/invontairefiltering.dart';

class Status {
  final int id;
  final String name;
  final Color color;

  Status({required this.id, required this.name, required this.color});
}

class InvontaireFilteringController extends GetxController {
  // Dependencies
  final Crud crud = Get.find();
  final UserController userController = Get.find();
  final LemplacementController lemplacementController = Get.find();
  final PointageController pointageController = Get.find();
  final InvontaireController invontaireController = Get.find();

  // State
  var isLoading = false.obs;
  var invontaireFilterings = <InvontaireFiltering>[].obs;
  var filteredListFiltering = <InvontaireFiltering>[].obs;

  // Filters
  final searchCtrl = TextEditingController();
  var selectedLempNo = Rxn<int>();
  var selectedStatus = Rxn<int>();
  var statusList = RxList<Status>([
    Status(id: 0, name: 'null', color: Colors.black),
    Status(id: 1, name: 'Différent de zéro', color: Colors.red),
    Status(id: 2, name: 'Égal à zéro', color: Colors.green),
  ]);

  bool get hasActiveFilters =>
      selectedLempNo.value != null || selectedStatus.value != null;

  @override
  void onInit() {
    super.onInit();
    // Delay initial fetch until after the first frame to ensure Overlay is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchInvontaire();
    });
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

  void resetFilters() {
    searchCtrl.clear();
    selectedLempNo.value = null;
    selectedStatus.value = null;
    fetchInvontaire();
  }

  void _filterLocalData() {
    final q = searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      filteredListFiltering.assignAll(invontaireFilterings);
      return;
    }

    final parts = q.split(' ').where((p) => p.isNotEmpty).toList();

    filteredListFiltering.assignAll(
      invontaireFilterings.where((item) {
        final text = '${item.invFelPrdNo ?? ''} ${item.invFelPrdNom ?? ''}'
            .toLowerCase();

        return parts.length > 1 ? parts.every(text.contains) : text.contains(q);
      }),
    );
  }

  // ------------------------------------------------------------
  // Fetch Data
  // ------------------------------------------------------------
  Future<void> fetchInvontaire() async {
    print("---fetchInvontaire");

    try {
      isLoading.value = true;

      invontaireFilterings.clear();

      // --------------------------------------------------
      // 1. Filter by emplacement (if selected)
      // --------------------------------------------------
      List<Invontaire> filtered = selectedLempNo.value != null
          ? invontaireController.invontaires
                .where((x) => x.invLempNo == selectedLempNo.value)
                .toList()
          : invontaireController.invontaires;

      // --------------------------------------------------
      // 2. Group by product number
      // --------------------------------------------------
      Map<String, List<Invontaire>> grouped = {};

      for (var item in filtered) {
        final key = item.invPrdNo ?? "_";
        grouped.putIfAbsent(key, () => []).add(item);
      }

      // --------------------------------------------------
      // 3. Convert groups to InvontaireFiltering
      // --------------------------------------------------
      invontaireFilterings.value = grouped.values
          .map((list) => InvontaireFiltering.fromInvontaires(list))
          .toList();

      // --------------------------------------------------
      // 4. Apply Status Filter
      // selectedStatus meaning:
      //   null → All
      //   1    → Only items with invFelDiff > 0
      //   2    → Only items with invFelDiff == 0
      // --------------------------------------------------
      if (selectedStatus.value == null) {
        // ✔ Show all
        filteredListFiltering.assignAll(invontaireFilterings);
      } else {
        filteredListFiltering.assignAll(
          invontaireFilterings.where((x) {
            final diff = x.invFelDiff;

            switch (selectedStatus.value) {
              case 0: // ✔ Only null diff
                return diff == null;

              case 1: // ✔ diff > 0
                return (diff ?? 0) > 0;

              case 2: // ✔ diff == 0, null does NOT count
                return diff == 0;

              default:
                return true;
            }
          }).toList(),
        );
      }
    } catch (e) {
      _errorSnack("Impossible de récupérer les données: ${e.toString()}");
    } finally {
      isLoading.value = false;
      update();
    }
  }

  // ------------------------------------------------------------
  // Excel Export
  // ------------------------------------------------------------
  Future<String?> exportFilteredToExcel({String? savePath}) async {
    if (filteredListFiltering.isEmpty) return null;

    final excel = Excel.createExcel();
    final sheet = excel['État inventaire'];

    final headerStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString("#2C3E50"),
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontColorHex: ExcelColor.fromHexString("#FFFFFF"),
      bold: true,
      fontSize: 12,
    );

    final altStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString("#ECF0F1"),
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    final headers = [
      'Code',
      'Désignation',
      'L\'emplacement',
      'Pointage 1',
      'Pointage 2',
      'Différence',
    ];

    _writeHeaderRow(sheet, headers, headerStyle);

    int rowIndex = 1;
    for (final item in filteredListFiltering) {
      _writeDataRow(sheet, item, rowIndex);

      if (rowIndex.isEven) {
        _applyRowStyle(sheet, rowIndex, headers.length, altStyle);
      }

      rowIndex++;
    }

    _setColumnWidths(sheet);

    return await _saveExcelFile(excel, savePath);
  }

  // ------------------------------------------------------------
  // Helpers: Excel
  // ------------------------------------------------------------
  void _writeHeaderRow(Sheet s, List<String> h, CellStyle style) {
    for (int i = 0; i < h.length; i++) {
      final cell = s.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
      );
      cell.value = TextCellValue(h[i]);
      cell.cellStyle = style;
    }
  }

  void _writeDataRow(Sheet s, InvontaireFiltering item, int row) {
    s.appendRow([
      TextCellValue(item.invFelPrdNo ?? ''),
      TextCellValue(item.invFelPrdNom ?? ''),
      TextCellValue(item.invFelLempNom ?? ''),
      DoubleCellValue(item.invFelP1 ?? 0),
      DoubleCellValue(item.invFelP2 ?? 0),
      DoubleCellValue(item.invFelDiff ?? 0),
    ]);
  }

  void _applyRowStyle(Sheet s, int row, int columns, CellStyle style) {
    for (int c = 0; c < columns; c++) {
      s
              .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
              .cellStyle =
          style;
    }
  }

  void _setColumnWidths(Sheet s) {
    s.setColumnWidth(0, 15);
    s.setColumnWidth(1, 70);
    s.setColumnWidth(2, 15);
    s.setColumnWidth(3, 20);
    s.setColumnWidth(4, 20);
    s.setColumnWidth(5, 20);
  }

  Future<String?> _saveExcelFile(Excel excel, String? savePath) async {
    try {
      final file = savePath?.isNotEmpty == true
          ? File(savePath!)
          : File(await _autoGenerateExportPath());

      final bytes = excel.encode();
      if (bytes == null) return null;

      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (e) {
      print("Export error: $e");
      return null;
    }
  }

  Future<String> _autoGenerateExportPath() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    final lemp = selectedLempNo.value != null
        ? "_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}"
        : '';

    final fileName = "etat_inventaire${lemp}_$timestamp.xlsx";

    return "${Directory.systemTemp.path}${Platform.pathSeparator}$fileName";
  }

  // ------------------------------------------------------------
  // Helpers: Formatting & UI
  // ------------------------------------------------------------
  String? _formatQty(InvontaireFiltering item) {
    final name = item.invFelPrdNom ?? '';
    final regex = RegExp(r'/\s*Qte\s*[:=]?\s*(\d+)\s*$', caseSensitive: false);

    return regex.hasMatch(name) ? name.replaceAll(regex, '').trim() : name;
  }

  String _formatDate(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  void _errorSnack(String msg) {
    // Schedule snackbar to show after the current frame is complete
    // This ensures the overlay widget is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        try {
          Get.showSnackbar(
            GetSnackBar(
              title: "Erreur",
              message: msg,
              duration: const Duration(seconds: 3),
              backgroundColor: Colors.red,
              icon: const Icon(Icons.error, color: Colors.white),
              snackPosition: SnackPosition.BOTTOM,
            ),
          );
        } catch (e) {
          // If overlay is still not available, just print the error
          print('Error showing snackbar: $msg (${e.toString()})');
        }
      } else {
        // Context not available, just print
        print('Error (no context): $msg');
      }
    });
  }
}
