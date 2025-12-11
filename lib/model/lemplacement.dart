class Lemplacement {
  int? lempNo;
  String lempNom;

  Lemplacement({this.lempNo, required this.lempNom});

  // Convert JSON to Lemplacement
  factory Lemplacement.fromJson(Map<String, dynamic> json) {
    return Lemplacement(lempNo: json['lemp_no'] ?? json['id'], lempNom: json['lemp_nom'] ?? '');
  }

  // Convert Lemplacement to JSON
  Map<String, dynamic> toJson() {
    return {'lemp_no': lempNo, 'lemp_nom': lempNom};
  }

  @override
  String toString() => 'Lemplacement(lempNo: $lempNo, lempNom: $lempNom)';
}
