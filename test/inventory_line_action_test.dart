import 'package:flutter_test/flutter_test.dart';
import 'package:invontaire_win/class/inventory_line_action.dart';
import 'package:invontaire_win/model/invontaire.dart';

void main() {
  test('stale revision explains that the line changed meanwhile', () {
    final msg = inventoryLineRefusalMessage(InventoryLineAction.delete, 409, {'code': 'stale_revision'});
    expect(msg, startsWith('Suppression refusée'));
    expect(msg, contains('modifiée entre-temps'));
  });

  test('missing rights, missing line and other errors', () {
    expect(inventoryLineRefusalMessage(InventoryLineAction.delete, 403, {}), 'Suppression refusée : droits administrateur requis.');
    expect(inventoryLineRefusalMessage(InventoryLineAction.restore, 404, {}), contains('introuvable'));
    expect(inventoryLineRefusalMessage(InventoryLineAction.restore, 500, {'message': 'boom'}),
        'Restauration refusée (code 500) : boom.');
  });

  test('line keeps revision, correction and deletion fields from the server', () {
    final line = Invontaire.fromJson({
      'inv_no': 5, 'inv_exp': '24+24', 'inv_qte': 48, 'inv_rev': 3, 'inv_corrected': true,
      'inv_deleted_at': '2026-12-08T08:00:00+00:00', 'inv_deleted_by_nom': 'softel',
    });
    expect(line.invRev, 3);
    expect(line.invCorrected, isTrue);
    expect(line.invDeletedAt, isNotNull);
    expect(line.invDeletedByNom, 'softel');
    final legacy = Invontaire.fromJson({'inv_no': 6, 'inv_exp': '2'});
    expect(legacy.invRev, 1);
    expect(legacy.invCorrected, isFalse);
  });
}
