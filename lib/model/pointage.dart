class Pointage {
  int? pntgNo;
  String pntgNom;

  Pointage({this.pntgNo, required this.pntgNom});

  // Convert JSON to Pointage
  factory Pointage.fromJson(Map<String, dynamic> json) {
    return Pointage(
      pntgNo: json['pntg_no'] ?? json['id'],
      pntgNom: json['pntg_nom'] ?? '',
    );
  }

  // Convert Pointage to JSON
  Map<String, dynamic> toJson() {
    return {'pntg_no': pntgNo, 'pntg_nom': pntgNom};
  }

  @override
  String toString() => 'Pointage(pntgNo: $pntgNo, pntgNom: $pntgNom)';
}
