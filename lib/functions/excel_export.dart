import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:invontaire_win/controllers/settings_controller.dart';

/// One exportable column: its settings key, sheet header, width and how to
/// read a cell from a row.
class ExcelColumn<T> {
  final String key;
  final String header;
  final double width;
  final CellValue Function(T row) cell;
  const ExcelColumn(this.key, this.header, this.width, this.cell);
}

/// Writes [rows] into a workbook that holds exactly one sheet
/// ([sheetName]), using only the [enabledKeys] columns in [columns] order,
/// and saves it to [path]. Returns the saved path, or null on failure.
///
/// `Excel.createExcel()` always starts with an empty "Sheet1"; it is renamed
/// to [sheetName] so the file never carries an empty extra sheet and opens
/// directly on the data.
Future<String?> writeSingleSheetExcel<T>({
  required String sheetName,
  required List<ExcelColumn<T>> columns,
  required List<String> enabledKeys,
  required List<T> rows,
  required String path,
}) async {
  try {
    final cols = [
      for (final c in columns)
        if (enabledKeys.contains(c.key)) c,
    ];
    if (cols.isEmpty) return null;

    final excel = Excel.createExcel();
    final initial = excel.getDefaultSheet() ?? 'Sheet1';
    if (initial != sheetName) excel.rename(initial, sheetName);
    // Drop any other sheet, just in case.
    for (final name in excel.sheets.keys.toList()) {
      if (name != sheetName) excel.delete(name);
    }
    excel.setDefaultSheet(sheetName);
    final sheet = excel[sheetName];

    final headerStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0369A1'),
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      bold: true,
      fontSize: 12,
    );
    final altStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#EFF6FB'),
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    for (var c = 0; c < cols.length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(cols[c].header);
      cell.cellStyle = headerStyle;
      sheet.setColumnWidth(c, cols[c].width);
    }

    for (var r = 0; r < rows.length; r++) {
      for (var c = 0; c < cols.length; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        cell.value = cols[c].cell(rows[r]);
        if (r.isOdd) cell.cellStyle = altStyle;
      }
    }

    final bytes = excel.encode();
    if (bytes == null) return null;
    final file = File(path);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  } catch (e) {
    debugPrint('Excel export error: $e');
    return null;
  }
}

/// Column headers come from the settings definition so the page, the
/// settings and the file stay in sync.
String headerFor(ExportType t, String key) =>
    t.columns.firstWhere((c) => c.key == key, orElse: () => ExportColumnDef(key, key)).label;

/// Temp-dir fallback path when no save path was chosen.
String tempExportPath(String fileName) =>
    '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName';
