import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:excel/excel.dart';
import 'package:collection/collection.dart';

import 'package:invontaire_win/class/crud.dart';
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
  final crud = Get.find<Crud>();
  final userController = Get.find<UserController>();
  final lemplacementController = Get.find<LemplacementController>();
  final pointageController = Get.find<PointageController>();
  final invontaireController = Get.find<InvontaireController>();

  // State
  var isLoading = false.obs;
  var invontaireFilterings = <InvontaireFiltering>[].obs;
  var filteredListFiltering = <InvontaireFiltering>[].obs;

  // Filters
  final searchCtrl = TextEditingController();
  var selectedLempNo = Rxn<int>();
  var selectedStatus = Rxn<int>();
  var statusList = <Status>[
    Status(id: 0, name: 'null', color: Colors.black),
    Status(id: 1, name: 'Différent de zéro', color: Colors.red),
    Status(id: 2, name: 'Égal à zéro', color: Colors.green),
  ].obs;

  bool get hasActiveFilters =>
      selectedLempNo.value != null || selectedStatus.value != null;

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
  void onSearchChanged(String query) => _filterLocalData(query: query);

  void resetFilters() {
    searchCtrl.clear();
    selectedLempNo.value = null;
    selectedStatus.value = null;
    fetchFilteringInvontaire(reset: true);
  }

  void _filterLocalData({String? query}) {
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
    query = query?.trim().toLowerCase();

    // Step 2: Apply search filter
    if (query?.isNotEmpty ?? false) {
      final parts = query!
          .split(' ')
          .map((p) => p.trim())
          .where((p) => p.isNotEmpty)
          .toList();

      filteredList = invontaireFilterings.where((item) {
        final text = '${item.invFelPrdNo ?? ''} ${item.invFelPrdNom ?? ''}'
            .toLowerCase();
        return parts.length > 1
            ? parts.every(text.contains)
            : text.contains(query!);
      }).toList();
    }

    // Step 4: Assign filtered list
    filteredListFiltering.assignAll(filteredList);
  }

  // ----------------------------
  // Fetch & Filter Data
  // ----------------------------
  Future<void> fetchFilteringInvontaire({bool reset = false}) async {
    print("Fetching filtering invontaire controller... Reset: $reset");
    isLoading.value = true;
    try {
      // Ensure source data is available
      if (reset || invontaireController.invontaires.isEmpty) {
        await invontaireController.fetchInvontaire(reset: reset);
      }

      // Filter by emplacement
      final filtered = invontaireController.invontaires.where(
        (x) =>
            selectedLempNo.value == null || x.invLempNo == selectedLempNo.value,
      );

      // Group by product number
      final grouped = groupBy(filtered, (Invontaire x) => x.invPrdNo ?? "_");

      // Convert to InvontaireFiltering
      invontaireFilterings.value = grouped.values
          .map((list) => InvontaireFiltering.fromInvontaires(list))
          .toList();

      _filterLocalData();
    } catch (e) {
      print("Failed to fetch Invontaire: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ----------------------------
  // Excel Export
  // ----------------------------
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

    // Header
    for (int i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
      );
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = headerStyle;
    }

    // Data
    for (
      int rowIndex = 0;
      rowIndex < filteredListFiltering.length;
      rowIndex++
    ) {
      final item = filteredListFiltering[rowIndex];
      sheet.appendRow([
        TextCellValue(item.invFelPrdNo ?? ''),
        TextCellValue(item.invFelPrdNom ?? ''),
        TextCellValue(item.invFelLempNom ?? ''),
        DoubleCellValue(item.invFelP1 ?? 0),
        DoubleCellValue(item.invFelP2 ?? 0),
        DoubleCellValue(item.invFelDiff ?? 0),
      ]);

      // Apply alternate row style
      if ((rowIndex + 1).isEven) {
        for (int c = 0; c < headers.length; c++) {
          sheet
                  .cell(
                    CellIndex.indexByColumnRow(
                      columnIndex: c,
                      rowIndex: rowIndex + 1,
                    ),
                  )
                  .cellStyle =
              altStyle;
        }
      }
    }

    // Column widths
    [
      15,
      70,
      15,
      20,
      20,
      20,
    ].asMap().forEach((i, width) => sheet.setColumnWidth(i, width.toDouble()));

    return await _saveExcelFile(excel, savePath);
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
    final lempName = selectedLempNo.value != null
        ? "_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}"
        : '';
    return "${Directory.systemTemp.path}${Platform.pathSeparator}etat_inventaire${lempName}_$timestamp.xlsx";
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
