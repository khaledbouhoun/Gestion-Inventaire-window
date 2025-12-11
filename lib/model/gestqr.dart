class Gestqr {
  int? gqrNo;
  int? gqrLempNo;
  String? gqrLempNom;
  int? gqrUsrNo;
  String? gqrUsrNom;
  String? gqrPrdNo;
  String? gqrPrdNom;
  String? gqrPrdQr;
  DateTime? gqrDate;

  Gestqr({this.gqrNo, this.gqrLempNo, this.gqrLempNom, this.gqrUsrNo, this.gqrUsrNom, this.gqrPrdNo, this.gqrPrdNom, this.gqrDate});

  Gestqr.fromJson(Map<String, dynamic> json) {
    gqrNo = json['gqr_no'];
    gqrLempNo = json['gqr_lemp_no'];
    gqrLempNom = json['gqr_lemp_nom'] ?? "";
    gqrUsrNo = json['gqr_usr_no'];
    gqrUsrNom = json['gqr_usr_nom'] ?? "";
    gqrPrdNo = json['gqr_prd_no'];
    gqrPrdNom = json['gqr_prd_nom'] ?? "";
    gqrPrdQr = json['gqr_prd_qr'];
    gqrDate = DateTime.parse(json['gqr_date']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['gqr_no'] = gqrNo;
    data['gqr_lemp_no'] = gqrLempNo;
    data['gqr_lemp_nom'] = gqrLempNom;
    data['gqr_usr_no'] = gqrUsrNo;
    data['gqr_usr_nom'] = gqrUsrNom;
    data['gqr_prd_no'] = gqrPrdNo;
    data['gqr_prd_nom'] = gqrPrdNom;
    data['gqr_prd_qr'] = gqrPrdQr;
    data['gqr_date'] = gqrDate;
    return data;
  }
}
