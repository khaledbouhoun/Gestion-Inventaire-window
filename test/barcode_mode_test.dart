import 'package:flutter_test/flutter_test.dart';
import 'package:invontaire_win/model/product.dart';
import 'package:invontaire_win/model/productimport.dart';

void main() {
  test('Product reads the barcode; empty means none', () {
    expect(Product.fromJson({'prd_no': 'P1', 'prd_nom': 'Vis', 'prd_barcode': '0612345678901'}).prdBarcode, '0612345678901');
    expect(Product.fromJson({'prd_no': 'P1', 'prd_nom': 'Vis', 'prd_barcode': ''}).prdBarcode, isNull);
    expect(Product.fromJson({'prd_no': 'P1', 'prd_nom': 'Vis'}).prdBarcode, isNull);
  });

  test('import report line keeps the barcode as text', () {
    final r = Reason.fromJson({'prd_no': 'A1', 'prd_nom': 'Article', 'prd_qte': 3, 'prd_barcode': '0012', 'status': 'success', 'reason': 'Created successfully'});
    expect(r.prdBarcode, '0012');
    expect(r.toJson()['prd_barcode'], '0012');
  });
}
