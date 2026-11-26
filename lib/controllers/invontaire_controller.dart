import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/pointage_controller.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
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
        final text = '${item.invPrdNo ?? ''} ${item.invPrdNom ?? ''}'
            .toLowerCase();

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

      if (res.statusCode == 200) {
        final list = (res.body as List)
            .map((x) => Invontaire.fromJson(x))
            .toList();
        invontaires.assignAll(list);

        // Apply local search filter immediately
        _filterLocalData();
      } else {
        invontaires.clear();
        filteredList.clear();
      }
    } catch (e) {
      print("Error fetching invontaire: $e");
      // Optional: Show snackbar
    } finally {
      isLoading.value = false;
    }
  }

  // ------------------------------------------------------------
  // Excel Export
  // ------------------------------------------------------------
  Future<String?> exportFilteredToExcel({String? savePath}) async {
    if (filteredList.isEmpty) return null;

    final excel = Excel.createExcel();
    final sheet = excel['Filtered Data'];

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
      'Utilisateur',
      'Emplacement',
      'Pointage',
      'Quantité',
      'Expression',
      'Date',
    ];

    _writeHeaderRow(sheet, headers, headerStyle);

    int rowIndex = 1;
    for (final item in filteredList) {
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

  void _writeDataRow(Sheet s, Invontaire item, int row) {
    s.appendRow([
      TextCellValue(item.invPrdNo ?? ''),
      TextCellValue(_formatQty(item) ?? ''),
      TextCellValue(item.invUsrNom ?? ''),
      TextCellValue(item.invLempNom ?? ''),
      TextCellValue(item.invPntgNom ?? ''),
      DoubleCellValue(item.invQte ?? 0.0),
      TextCellValue(item.invExp ?? ''),
      TextCellValue(
        DateFormat('yyyy-MM-dd HH:mm').format(item.invDate ?? DateTime.now()),
      ),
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
    s.setColumnWidth(4, 10);
    s.setColumnWidth(5, 10);
    s.setColumnWidth(6, 20);
    s.setColumnWidth(7, 15);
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

    final user = selectedUsrNo.value != null
        ? userController.users
              .firstWhere((x) => x.usrNo == selectedUsrNo.value)
              .usrNom
        : '';

    final lemp = selectedLempNo.value != null
        ? "_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}"
        : '';

    final fileName = "export$user${lemp}_$timestamp.xlsx";

    return "${Directory.systemTemp.path}${Platform.pathSeparator}$fileName";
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
