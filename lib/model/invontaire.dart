import 'package:invontaire_win/functions/quantity_expression.dart';

class Invontaire {
  int? invNo;
  int? invLempNo;
  String? invLempNom;
  int? invPntgNo;
  String? invPntgNom;
  int? invUsrNo;
  String? invUsrNom;
  String? invPrdNo;
  String? invPrdNom;
  String? invExp;
  double? invQte;
  DateTime? invDate;

  /// Server revision: sent back as base_rev so a correction or deletion is
  /// refused (409 stale_revision) if the line changed in the meantime.
  int invRev = 1;

  /// True once an administrator corrected the line.
  bool invCorrected = false;

  /// Deleted lines only (GET /invontaies?deleted=1).
  DateTime? invDeletedAt;
  String? invDeletedByNom;

  /// Table order: newest counting first (by date, then by line number);
  /// lines without a date go last.
  static int newestFirst(Invontaire a, Invontaire b) {
    final da = a.invDate, db = b.invDate;
    if (da != null && db != null) {
      final c = db.compareTo(da);
      if (c != 0) return c;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    return (b.invNo ?? 0).compareTo(a.invNo ?? 0);
  }

  Invontaire({
    this.invNo,
    this.invLempNo,
    this.invLempNom,
    this.invPntgNo,
    this.invPntgNom,
    this.invUsrNo,
    this.invUsrNom,
    this.invPrdNo,
    this.invPrdNom,
    this.invExp,
    this.invQte,
    this.invDate,
  });

  Invontaire.fromJson(Map<String, dynamic> json) {
    invNo = json['inv_no'];
    invLempNo = json['inv_lemp_no'];
    invLempNom = json['inv_lemp_nom'];
    invPntgNo = json['inv_pntg_no'];
    invPntgNom = json['inv_pntg_nom'];
    invUsrNo = json['inv_usr_no'];
    invUsrNom = json['inv_usr_nom'];
    invPrdNo = json['inv_prd_no'];
    invPrdNom = json['inv_prd_nom'];
    invExp = json['inv_exp'];
    final rawQte = json['inv_qte'];
    invQte = rawQte is num ? rawQte.toDouble() : calculate(invExp);
    invDate = json['inv_date'] != null ? DateTime.tryParse(json['inv_date'].toString()) : null;
    final rawRev = json['inv_rev'];
    invRev = rawRev is num ? rawRev.toInt() : (int.tryParse('${rawRev ?? ''}') ?? 1);
    invCorrected = json['inv_corrected'] == true || json['inv_corrected'] == 1;
    invDeletedAt = json['inv_deleted_at'] != null ? DateTime.tryParse(json['inv_deleted_at'].toString())?.toLocal() : null;
    invDeletedByNom = json['inv_deleted_by_nom'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['inv_no'] = invNo;
    data['inv_lemp_no'] = invLempNo;
    data['inv_lemp_nom'] = invLempNom;
    data['inv_pntg_no'] = invPntgNo;
    data['inv_pntg_nom'] = invPntgNom;
    data['inv_usr_no'] = invUsrNo;
    data['inv_usr_nom'] = invUsrNom;
    data['inv_prd_no'] = invPrdNo;
    data['inv_prd_nom'] = invPrdNom;
    data['inv_exp'] = invExp;
    data['inv_date'] = invDate?.toIso8601String();
    return data;
  }

  /// Value of the expression when the server sent no quantity. Null (shown
  /// as "—") when the expression is invalid: never a misleading 0.
  double? calculate(String? expr) => evaluateQuantity(expr);
}
