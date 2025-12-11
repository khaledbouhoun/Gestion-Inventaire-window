import 'package:math_expressions/math_expressions.dart';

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
    invQte = calculate(invExp);
    invDate = DateTime.parse(json['inv_date']);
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

  double calculate(String? expr) {
    try {
      Parser p = Parser();
      Expression exp = p.parse(expr!);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      return eval;
    } catch (e) {
      print("Evaluation Error: $e");
      return 0.00;
    }
  }
}
