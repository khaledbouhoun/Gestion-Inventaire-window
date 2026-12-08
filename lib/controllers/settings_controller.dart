import 'package:get/get.dart';
import 'package:invontaire_win/class/crud.dart';
import 'package:invontaire_win/constant/linkapi.dart';
import 'package:invontaire_win/main.dart' show MyServices;
import 'package:shared_preferences/shared_preferences.dart';

/// The three list pages that export to Excel.
enum ExportType { inventaire, etat, etiquettes }

/// One column an export can include. [key] is stable and stored in prefs;
/// [label] is the default header written in the sheet.
class ExportColumnDef {
  final String key;
  final String label;
  const ExportColumnDef(this.key, this.label);
}

extension ExportTypeInfo on ExportType {
  String get id => switch (this) {
        ExportType.inventaire => 'inventaire',
        ExportType.etat => 'etat',
        ExportType.etiquettes => 'etiquettes',
      };

  String get title => switch (this) {
        ExportType.inventaire => 'Inventaire',
        ExportType.etat => 'État Inventaire',
        ExportType.etiquettes => 'Étiquettes',
      };

  /// Default sheet name. Excel limits sheet names to 31 characters.
  String get defaultSheetName => title;

  List<ExportColumnDef> get columns => switch (this) {
        ExportType.inventaire => const [
            ExportColumnDef('code', 'Code'),
            ExportColumnDef('designation', 'Désignation'),
            ExportColumnDef('qte_stock', 'Qté Stock'),
            ExportColumnDef('qte_inventaire', 'Qté Inventaire'),
            ExportColumnDef('ecart', 'Écart'),
            ExportColumnDef('emplacement', 'Emplacement'),
            ExportColumnDef('pointage', 'Pointage'),
            ExportColumnDef('utilisateur', 'Utilisateur'),
            ExportColumnDef('expression', 'Expression'),
            ExportColumnDef('date', 'Date'),
          ],
        ExportType.etat => const [
            ExportColumnDef('code', 'Code'),
            ExportColumnDef('designation', 'Désignation'),
            ExportColumnDef('emplacement', 'Emplacement'),
            ExportColumnDef('qte_stock', 'Qté Stock'),
            ExportColumnDef('pointage1', 'Pointage 1'),
            ExportColumnDef('pointage2', 'Pointage 2'),
            ExportColumnDef('ecart', 'Écart (P2 − P1)'),
            ExportColumnDef('statut', 'Statut'),
          ],
        ExportType.etiquettes => const [
            ExportColumnDef('code', 'Code'),
            ExportColumnDef('designation', 'Désignation'),
            ExportColumnDef('qr', 'QR'),
            ExportColumnDef('emplacement', 'Emplacement'),
            ExportColumnDef('utilisateur', 'Utilisateur'),
            ExportColumnDef('date', 'Date'),
          ],
      };
}

/// User preferences for Excel exports and CSV imports, persisted with
/// SharedPreferences.
class SettingsController extends GetxController {
  static const defaultCodeColumn = 'code';
  static const defaultDesignationColumn = 'designation';
  static const defaultQteColumn = 'qte';

  /// Client types (stored on the server, shared by every phone).
  static const modeQr = 'qr';
  static const modeBarcode = 'barcode';

  SharedPreferences get _prefs => Get.find<MyServices>().sharedPreferences;

  // Export settings, per type.
  final sheetNames = <ExportType, String>{}.obs;
  final filePrefixes = <ExportType, String>{}.obs;

  /// Column keys the user turned off, per type. Stored as "excluded" so new
  /// columns added in a later version are included by default.
  final excludedColumns = <ExportType, Set<String>>{}.obs;

  // Import settings (CSV header names).
  final codeColumn = defaultCodeColumn.obs;
  final designationColumn = defaultDesignationColumn.obs;
  final qteColumn = defaultQteColumn.obs;

  /// Header of the barcode column; empty = no barcode imported.
  final barcodeColumn = ''.obs;

  // Client type (server setting). Null until read from the server.
  final clientMode = Rx<String?>(null);
  final clientModeBusy = false.obs;
  final clientModeError = Rx<String?>(null);
  bool get barcodeMode => clientMode.value == modeBarcode;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  String _k(ExportType t, String field) => 'export.${t.id}.$field';

  void _load() {
    for (final t in ExportType.values) {
      sheetNames[t] = _prefs.getString(_k(t, 'sheet')) ?? t.defaultSheetName;
      filePrefixes[t] = _prefs.getString(_k(t, 'prefix')) ?? '';
      excludedColumns[t] = (_prefs.getStringList(_k(t, 'excluded')) ?? const []).toSet();
    }
    codeColumn.value = _prefs.getString('import.code') ?? defaultCodeColumn;
    designationColumn.value = _prefs.getString('import.designation') ?? defaultDesignationColumn;
    qteColumn.value = _prefs.getString('import.qte') ?? defaultQteColumn;
    barcodeColumn.value = _prefs.getString('import.barcode') ?? '';
  }

  // ---------------- Client type (server) ----------------

  /// Reads the client type from the server (GET /api/settings).
  Future<void> loadClientMode() async {
    clientModeBusy.value = true;
    clientModeError.value = null;
    try {
      final res = await Get.find<Crud>().get(AppLink.settings);
      final body = res.body;
      if (res.statusCode == 200 && body is Map) {
        clientMode.value = body['client_mode'] == modeBarcode ? modeBarcode : modeQr;
      } else if (res.statusCode == 404) {
        clientModeError.value = 'Le serveur ne connaît pas encore ce réglage : mettez à jour l’API.';
      } else {
        clientModeError.value = 'Lecture impossible (HTTP ${res.statusCode}).';
      }
    } catch (e) {
      clientModeError.value = 'Serveur injoignable : $e';
    } finally {
      clientModeBusy.value = false;
    }
  }

  /// Changes the client type for every phone (POST /api/settings, admin).
  /// Returns true when the server saved it.
  Future<bool> setClientMode(String mode) async {
    clientModeBusy.value = true;
    clientModeError.value = null;
    try {
      final res = await Get.find<Crud>().post(AppLink.settings, {'client_mode': mode});
      final body = res.body;
      if (res.statusCode == 200 && body is Map) {
        clientMode.value = body['client_mode'] == modeBarcode ? modeBarcode : modeQr;
        return true;
      }
      clientModeError.value = res.statusCode == 403
          ? 'Réservé aux administrateurs.'
          : 'Enregistrement refusé (HTTP ${res.statusCode}).';
      return false;
    } catch (e) {
      clientModeError.value = 'Serveur injoignable : $e';
      return false;
    } finally {
      clientModeBusy.value = false;
    }
  }

  // ---------------- Export ----------------

  /// Sheet name to write, sanitised for Excel (no []:*?/\ and ≤ 31 chars).
  String sheetName(ExportType t) {
    var name = (sheetNames[t] ?? '').replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
    if (name.isEmpty) name = t.defaultSheetName;
    return name.length > 31 ? name.substring(0, 31) : name;
  }

  bool isColumnEnabled(ExportType t, String key) => !(excludedColumns[t]?.contains(key) ?? false);

  /// Enabled column keys in display order. Never empty: if everything was
  /// turned off, falls back to all columns.
  List<String> enabledColumns(ExportType t) {
    final keys = [for (final c in t.columns) if (isColumnEnabled(t, c.key)) c.key];
    return keys.isEmpty ? [for (final c in t.columns) c.key] : keys;
  }

  /// Applies the optional prefix to a default export file name.
  String exportFileName(ExportType t, String base) {
    final prefix = (filePrefixes[t] ?? '').trim().replaceAll(RegExp(r'[<>:"/\\|?*]'), '');
    return prefix.isEmpty ? base : '${prefix}_$base';
  }

  void setSheetName(ExportType t, String v) {
    sheetNames[t] = v;
    _prefs.setString(_k(t, 'sheet'), v);
  }

  void setFilePrefix(ExportType t, String v) {
    filePrefixes[t] = v;
    _prefs.setString(_k(t, 'prefix'), v);
  }

  void setColumnEnabled(ExportType t, String key, bool enabled) {
    final set = {...?excludedColumns[t]};
    enabled ? set.remove(key) : set.add(key);
    // Keep at least one column.
    if (set.length >= t.columns.length) return;
    excludedColumns[t] = set;
    _prefs.setStringList(_k(t, 'excluded'), set.toList());
  }

  void resetExport(ExportType t) {
    setSheetName(t, t.defaultSheetName);
    setFilePrefix(t, '');
    excludedColumns[t] = <String>{};
    _prefs.remove(_k(t, 'excluded'));
  }

  // ---------------- Import ----------------

  void setImportColumns({String? code, String? designation, String? qte, String? barcode}) {
    if (barcode != null) {
      barcodeColumn.value = barcode.trim();
      _prefs.setString('import.barcode', barcodeColumn.value);
    }
    if (code != null) {
      codeColumn.value = code.trim();
      _prefs.setString('import.code', codeColumn.value);
    }
    if (designation != null) {
      designationColumn.value = designation.trim();
      _prefs.setString('import.designation', designationColumn.value);
    }
    if (qte != null) {
      qteColumn.value = qte.trim();
      _prefs.setString('import.qte', qteColumn.value);
    }
  }

  void resetImport() => setImportColumns(
        code: defaultCodeColumn,
        designation: defaultDesignationColumn,
        qte: defaultQteColumn,
        barcode: '',
      );
}
