import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';
import 'package:invontaire_win/functions/excel_export.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/model/gestqr.dart';
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GestqrController extends GetxController {
  final Crud crud = Get.find<Crud>();
  final UserController userController = Get.find<UserController>();
  final LemplacementController lemplacementController =
      Get.find<LemplacementController>();

  // --- State Variables ---
  var isLoading = false.obs;
  var gestqrs = <Gestqr>[].obs;
  var filteredList = <Gestqr>[].obs;

  // Selection (row keys). Cleared on resetFilters (also called on page switch).
  final selected = <String>{}.obs;
  static String keyOf(Gestqr x) => '${x.gqrNo}_${x.gqrPrdNo}';
  List<Gestqr> get selectedItems =>
      filteredList.where((x) => selected.contains(keyOf(x))).toList();

  // --- Filter Controls (Moved from View) ---
  final TextEditingController searchCtrl = TextEditingController();

  var selectedLempNo = Rxn<int?>();
  var selectedUsrNo = Rxn<int?>();
  var dateFrom = Rxn<DateTime>();
  var dateTo = Rxn<DateTime>();

  // Computed property to check if any advanced filter is active
  bool get hasActiveFilters =>
      selectedLempNo.value != null ||
      selectedUsrNo.value != null ||
      dateFrom.value != null ||
      dateTo.value != null;

  @override
  void onClose() {
    searchCtrl.dispose();
    super.onClose();
  }

  // --- Actions ---

  void onSearchChanged(String val) {
    // If only searching text, filter locally to save bandwidth
    _filterLocalData();
  }

  void resetFilters() {
    selected.clear();
    searchCtrl.clear();
    selectedLempNo.value = null;
    selectedUsrNo.value = null;
    dateFrom.value = null;
    dateTo.value = null;
    fetchGestqr(); // Reset list to default
  }

  // --- Data Fetching ---

  Future<void> fetchGestqr() async {
    try {
      isLoading.value = true;

      Map<String, dynamic> queryParams = {};

      // Add params only if they exist
      if (selectedLempNo.value != null) {
        queryParams['lemp_no'] = selectedLempNo.value.toString();
      }
      if (selectedUsrNo.value != null) {
        queryParams['usr_no'] = selectedUsrNo.value.toString();
      }
      if (dateFrom.value != null) {
        queryParams['date_from'] = _formatDate(dateFrom.value!);
      }
      if (dateTo.value != null) {
        queryParams['date_to'] = _formatDate(dateTo.value!);
      }

      Uri baseUri = Uri.parse(AppLink.gestqr);
      Uri finalUri = baseUri.replace(queryParameters: queryParams);

      var response = await crud.get(finalUri.toString());

      if (response.statusCode == 200) {
        List<dynamic> data = response.body;
        gestqrs.assignAll(data.map((e) => Gestqr.fromJson(e)));
        // Re-apply the active search on the fresh data. The search text is
        // never sent to the API (it matched prd_no exactly and emptied the
        // list on refresh); it is always filtered locally.
        _filterLocalData();
      }
      // On a non-200 response keep the current list instead of emptying it.
    } catch (e) {
      print("Error: $e");
      Get.showSnackbar(
        const GetSnackBar(
          title: "Erreur",
          message: "Impossible de récupérer les données",
          duration: Duration(seconds: 3),
          backgroundColor: Colors.red,
          icon: Icon(Icons.error, color: Colors.white),
          snackPosition: SnackPosition.BOTTOM,
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _filterLocalData() {
    final q = searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      filteredList.assignAll(gestqrs);
      return;
    }

    final parts = q.split(' ').where((p) => p.isNotEmpty).toList();

    // Search only in local `gestqrs` (all data available locally)
    final results = gestqrs.where((item) {
      final name = item.gqrPrdNom?.toLowerCase() ?? '';
      final code = item.gqrPrdNo?.toLowerCase() ?? '';
      final text = '$code $name';

      if (parts.length > 1) {
        return parts.every((word) => text.contains(word));
      } else {
        return name.contains(q) || code.contains(q);
      }
    }).toList();

    filteredList.assignAll(results);
  }

  /// Exports [items] when given and non-empty, otherwise the filtered list.
  Future<String?> exportFilteredToExcel({String? savePath, List<Gestqr>? items}) async {
    final rows = items != null && items.isNotEmpty ? items : filteredList.toList();
    if (rows.isEmpty) return null;

    const t = ExportType.etiquettes;
    final settings = Get.find<SettingsController>();
    String two(int v) => v.toString().padLeft(2, '0');
    String date(DateTime? d) => d == null
        ? ''
        : '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';

    final columns = <ExcelColumn<Gestqr>>[
      ExcelColumn('code', headerFor(t, 'code'), 15, (x) => TextCellValue(x.gqrPrdNo ?? '')),
      ExcelColumn('designation', headerFor(t, 'designation'), 60, (x) => TextCellValue(_formatQty(x) ?? '')),
      ExcelColumn('qr', headerFor(t, 'qr'), 60, (x) => TextCellValue(x.gqrPrdQr ?? '')),
      ExcelColumn('emplacement', headerFor(t, 'emplacement'), 20, (x) => TextCellValue(x.gqrLempNom ?? '')),
      ExcelColumn('utilisateur', headerFor(t, 'utilisateur'), 16, (x) => TextCellValue(x.gqrUsrNom ?? '')),
      ExcelColumn('date', headerFor(t, 'date'), 18, (x) => TextCellValue(date(x.gqrDate))),
    ];

    String path;
    if (savePath != null && savePath.isNotEmpty) {
      path = savePath;
    } else {
      final user = userController.users.firstWhereOrNull((x) => x.usrNo == selectedUsrNo.value)?.usrNom;
      final lemp = lemplacementController.lemplacements.firstWhereOrNull((x) => x.lempNo == selectedLempNo.value)?.lempNom;
      path = tempExportPath(settings.exportFileName(
        t,
        'etiquettes${user == null ? '' : '_$user'}${lemp == null ? '' : '_$lemp'}_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      ));
    }

    return writeSingleSheetExcel<Gestqr>(
      sheetName: settings.sheetName(t),
      columns: columns,
      enabledKeys: settings.enabledColumns(t),
      rows: rows,
      path: path,
    );
  }

  /// Prints one 50×30 mm label. Used by the Articles page only; the
  /// Étiquettes page exports to Excel and has no print actions.
  Future<void> printSingle(Gestqr item) async {
    await Printing.layoutPdf(
      name: 'Label_${item.gqrPrdNo}',
      format: const PdfPageFormat(50 * PdfPageFormat.mm, 30 * PdfPageFormat.mm),
      onLayout: (format) async => await _generatePdf([item]),
    );
  }

  Future<Uint8List> _generatePdf(List<Gestqr> items) async {
    final pdf = pw.Document();
    const pageFormat = PdfPageFormat(50 * PdfPageFormat.mm, 30 * PdfPageFormat.mm);
    for (var item in items) {
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(2 * PdfPageFormat.mm),
          build: (pw.Context context) => _buildPdfLayout(item),
        ),
      );
    }
    return pdf.save();
  }

  pw.Widget _buildPdfLayout(Gestqr item) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 18 * PdfPageFormat.mm,
          height: 18 * PdfPageFormat.mm,
          child: pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: item.gqrPrdNo ?? "", drawText: false),
        ),
        pw.SizedBox(width: 2 * PdfPageFormat.mm),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(item.gqrPrdNom ?? "Inconnu", maxLines: 3,
                  style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text("ID: ${item.gqrPrdNo}", style: const pw.TextStyle(fontSize: 5)),
              pw.Spacer(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [_pdfBox("P1"), _pdfBox("P2")],
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _pdfBox(String txt) {
    return pw.Row(
      children: [
        pw.Container(width: 4, height: 4, decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5))),
        pw.SizedBox(width: 1),
        pw.Text(txt, style: const pw.TextStyle(fontSize: 5)),
      ],
    );
  }

  // --- Utils ---

  String? _formatQty(Gestqr item) {
    String cleanName = item.gqrPrdNom ?? "No Name";

    if (item.gqrPrdNom != null) {
      final qtyRegex = RegExp(
        r'/\s*Qte\s*[:=]?\s*(\d+)\s*$',
        caseSensitive: false,
      );
      final match = qtyRegex.firstMatch(item.gqrPrdNom!);
      if (match != null) {
        cleanName = item.gqrPrdNom!.replaceAll(qtyRegex, '').trim();
      }
    }
    return cleanName;
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
