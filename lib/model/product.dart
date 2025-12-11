class Product {
  final String prdNo;
  final String prdNom;
  final String prdqr;

  Product({required this.prdNo, required this.prdNom, required this.prdqr});

  /// Convert Product to JSON for API requests
  Map<String, dynamic> toJson() {
    return {'prd_no': prdNo, 'prd_nom': prdNom, 'prdqr': prdqr};
  }

  /// Create Product from JSON response
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(prdNo: json['prd_no'] ?? '', prdNom: json['prd_nom'] ?? '', prdqr: json['prdqr'] ?? '');
  }
}
