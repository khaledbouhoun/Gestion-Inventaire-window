import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/controllers/lemplacement_controller.dart';
import 'package:invontaire_win/controllers/user_controller.dart';
import 'package:invontaire_win/model/gestqr.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:excel/excel.dart';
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

  // --- Filter Controls (Moved from View) ---
  final TextEditingController searchCtrl = TextEditingController();
  final TextEditingController idFromCtrl = TextEditingController();
  final TextEditingController idToCtrl = TextEditingController();

  var selectedLempNo = Rxn<int?>();
  var selectedUsrNo = Rxn<int?>();
  var dateFrom = Rxn<DateTime>();
  var dateTo = Rxn<DateTime>();

  // Computed property to check if any advanced filter is active
  bool get hasActiveFilters =>
      selectedLempNo.value != null ||
      selectedUsrNo.value != null ||
      dateFrom.value != null ||
      dateTo.value != null ||
      idFromCtrl.text.isNotEmpty;

  @override
  void onClose() {
    searchCtrl.dispose();
    idFromCtrl.dispose();
    idToCtrl.dispose();
    super.onClose();
  }

  // --- Actions ---

  void onSearchChanged(String val) {
    // If only searching text, filter locally to save bandwidth
    _filterLocalData();
  }

  void resetFilters() {
    searchCtrl.clear();
    idFromCtrl.clear();
    idToCtrl.clear();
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
      if (selectedLempNo.value != null)
        queryParams['lemp_no'] = selectedLempNo.value.toString();
      if (selectedUsrNo.value != null)
        queryParams['usr_no'] = selectedUsrNo.value.toString();
      if (searchCtrl.text.isNotEmpty)
        queryParams['prd_no'] = searchCtrl.text
            .trim(); // Assuming backend searches name/id via prd_no param
      if (dateFrom.value != null)
        queryParams['date_from'] = _formatDate(dateFrom.value!);
      if (dateTo.value != null)
        queryParams['date_to'] = _formatDate(dateTo.value!);
      if (idFromCtrl.text.isNotEmpty) queryParams['id_from'] = idFromCtrl.text;
      if (idToCtrl.text.isNotEmpty) queryParams['id_to'] = idToCtrl.text;

      Uri baseUri = Uri.parse(AppLink.gestqr);
      Uri finalUri = baseUri.replace(queryParameters: queryParams);

      var response = await crud.get(finalUri.toString());

      if (response.statusCode == 200) {
        List<dynamic> data = response.body;
        gestqrs.value = data.map((e) => Gestqr.fromJson(e)).toList();
        filteredList.assignAll(gestqrs);
      } else {
        filteredList.clear();
      }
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

  Future<String?> exportFilteredToExcel({String? savePath}) async {
    if (filteredList.isEmpty) {
      return null;
    }

    // 1. إنشاء مصنف (Workbook) Excel جديد
    final Excel excel = Excel.createExcel();
    const String sheetName = 'Filtered Data';

    // إنشاء ورقة العمل الرئيسية
    final Sheet sheet = excel[sheetName];

    // 2. تطبيق تنسيق الرأس (Styling)
    // تنسيق حديث (أزرق داكن/كحلي كخلفية، خطوط بيضاء سميكة)
    CellStyle headerStyle = CellStyle(
      // خلفية زرقاء داكنة جذابة
      backgroundColorHex: ExcelColor.fromHexString("#2C3E50"),
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 12,
      fontColorHex: ExcelColor.fromHexString("#FFFFFF"), // نص أبيض
      bold: true,
      // إضافة حدود خفيفة
      // bottomBorder: Border(
      //   borderStyle: BorderStyle.Thin,
      //   borderColorHex: ExcelColor.fromHexString("#7f8c8d"),
      // ),
    );

    // تنسيق لخلايا البيانات (لون خلفية فاتح بديل)
    CellStyle altStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString(
        "#ECF0F1",
      ), // رمادي فاتح جداً
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    // 3. كتابة صف الرأس وتطبيق التنسيق
    List<String> headers = ['Code', 'Désignation', 'QR'];
    int headerRowIndex = 0;
    for (int col = 0; col < headers.length; col++) {
      var cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: headerRowIndex),
      );
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = headerStyle;
    }

    // 4. تعبئة البيانات وتطبيق التنسيق البديل
    int itemsExported = 0;
    for (var item in filteredList) {
      String rawPrNo = item.gqrPrdNo ?? '';

      final TextCellValue codeCell = TextCellValue(rawPrNo);

      final TextCellValue nomCell = TextCellValue(_formatQty(item) ?? '');
      final TextCellValue qrCell = TextCellValue(item.gqrPrdQr ?? '');

      // إضافة الصف
      sheet.appendRow([codeCell, nomCell, qrCell]);

      // تطبيق التنسيق البديل على الصفوف الزوجية لتحسين القراءة (Zebra Stripping)
      if (itemsExported % 2 == 0) {
        // الصف الذي كتبناه للتو هو maxRows - 1
        sheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: 0,
                    rowIndex: sheet.maxRows - 1,
                  ),
                )
                .cellStyle =
            altStyle;
        sheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: 1,
                    rowIndex: sheet.maxRows - 1,
                  ),
                )
                .cellStyle =
            altStyle;
        sheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: 2,
                    rowIndex: sheet.maxRows - 1,
                  ),
                )
                .cellStyle =
            altStyle;
      }

      itemsExported++;
    }

    // 5. ضبط عرض الأعمدة تلقائياً (AutoFit)
    sheet.setColumnWidth(0, 15); // عمود Code (عرض 15)
    sheet.setColumnWidth(1, 70); // عمود Désignation (عرض 40 لتغطية الوصف)
    sheet.setColumnWidth(2, 80); // عمود QR (عرض 12)

    // 6. تحديد مسار الحفظ (باستخدام المنطق الأصلي)
    try {
      final File file;

      if (savePath != null && savePath.isNotEmpty) {
        file = File(savePath);
      } else {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        // file name format: export_user_lemplacement_timestamp.xlsx
        String? selectedUserNoPath;
        if (selectedUsrNo.value != null) {
          selectedUserNoPath = userController.users
              .firstWhere((x) => x.usrNo == selectedUsrNo.value)
              .usrNom;
        }
        String? selectedLempNoPath;
        if (selectedLempNo.value != null) {
          selectedLempNoPath =
              '_${lemplacementController.lemplacements.firstWhere((x) => x.lempNo == selectedLempNo.value).lempNom}';
        }
        final fileName =
            'export${selectedUserNoPath ?? ''}${selectedLempNoPath ?? ''}_$timestamp.xlsx';
        final tempDir = Directory.systemTemp;
        file = File('${tempDir.path}${Platform.pathSeparator}$fileName');
      }

      // 7. حفظ المصنف وكتابة البايتات باستخدام excel.encode()
      final List<int>? fileBytes = excel.encode();

      if (fileBytes != null) {
        await file.writeAsBytes(fileBytes, flush: true);
        return file.path;
      } else {
        return null;
      }
    } catch (e) {
      print('Export error: $e');
      return null;
    }
  }

  Future<void> printSingle(Gestqr item) async {
    await Printing.layoutPdf(
      name: 'Label_${item.gqrPrdNo}',
      format: const PdfPageFormat(50 * PdfPageFormat.mm, 30 * PdfPageFormat.mm),
      onLayout: (format) async => await _generatePdf([item]),
    );
  }

  /// Prints all items currently visible in the filtered list
  Future<void> printAllFiltered() async {
    if (filteredList.isEmpty) {
      Get.showSnackbar(
        const GetSnackBar(
          title: "Attention",
          message: "La liste est vide, rien à imprimer.",
          duration: Duration(seconds: 3),
          backgroundColor: Colors.orange,
          icon: Icon(Icons.warning, color: Colors.white),
          snackPosition: SnackPosition.BOTTOM,
        ),
      );
      return;
    }

    await Printing.layoutPdf(
      name: 'Batch_Labels_${DateTime.now().millisecondsSinceEpoch}',
      // We set the format for the printer, but the PDF generation loop handles page creation
      format: const PdfPageFormat(50 * PdfPageFormat.mm, 30 * PdfPageFormat.mm),
      onLayout: (format) async => await _generatePdf(filteredList),
    );
  }

  /// Prints an explicit selection of labels (used by the multi-select UI).
  Future<void> printItems(List<Gestqr> items) async {
    if (items.isEmpty) return;
    await Printing.layoutPdf(
      name: 'Labels_${DateTime.now().millisecondsSinceEpoch}',
      format: const PdfPageFormat(50 * PdfPageFormat.mm, 30 * PdfPageFormat.mm),
      onLayout: (format) async => await _generatePdf(items),
    );
  }

  Future<Uint8List> _generatePdf(List<Gestqr> items) async {
    final pdf = pw.Document();
    const pageFormat = PdfPageFormat(
      50 * PdfPageFormat.mm,
      30 * PdfPageFormat.mm,
    );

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
          child: pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: item.gqrPrdNo ?? "",
            drawText: false,
          ),
        ),
        pw.SizedBox(width: 2 * PdfPageFormat.mm),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                item.gqrPrdNom ?? "Inconnu",
                maxLines: 3,
                style: pw.TextStyle(
                  fontSize: 7,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                "ID: ${item.gqrPrdNo}",
                style: const pw.TextStyle(fontSize: 5),
              ),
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
        pw.Container(
          width: 4,
          height: 4,
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
        ),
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
