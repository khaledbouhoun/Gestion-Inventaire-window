import 'package:intl/intl.dart';

/// Parses a quantity that the API may send as a number, a numeric string,
/// an empty string or null.
double? parseQte(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final text = value.toString().trim().replaceAll(',', '.');
  if (text.isEmpty) return null;
  return double.tryParse(text);
}

final NumberFormat _frNumber = NumberFormat('#,##0.##', 'fr_FR');

/// Formats a number the French way: space as thousands separator, comma as
/// decimal separator, no trailing zeros (1234.5 -> "1 234,5", 5.0 -> "5").
String formatQte(num value) =>
    _frNumber.format(value).replaceAll(' ', ' ');

/// Short alias for display counts.
String fmtNum(num value) => formatQte(value);

class Product {
  final String prdNo;
  final String prdNom;
  final String prdqr;
  final double? prdQte;

  Product({required this.prdNo, required this.prdNom, required this.prdqr, this.prdQte});

  /// Convert Product to JSON for API requests
  Map<String, dynamic> toJson() {
    return {'prd_no': prdNo, 'prd_nom': prdNom, 'prdqr': prdqr, 'prd_qte': prdQte};
  }

  /// Create Product from JSON response
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      prdNo: json['prd_no'] ?? '',
      prdNom: json['prd_nom'] ?? '',
      prdqr: json['prdqr'] ?? '',
      prdQte: parseQte(json['prd_qte']),
    );
  }
}
