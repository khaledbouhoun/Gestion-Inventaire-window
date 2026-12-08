import 'package:flutter_test/flutter_test.dart';
import 'package:invontaire_win/class/delete_refusal.dart';

void main() {
  test('409 in_use names what still uses the item', () {
    final msg = deleteRefusalMessage('ce produit', 409, {
      'status': 'error',
      'code': 'in_use',
      'message': 'This product is still used by 4 inventory line(s), 1 QR record(s). Nothing was deleted.',
      'usage': {'invontaie': 4, 'gestqr': 1},
    });
    expect(msg, contains('Suppression refusée'));
    expect(msg, contains("4 ligne(s) d'inventaire"));
    expect(msg, contains('1 enregistrement(s) QR'));
    expect(msg, contains("Rien n'a été supprimé"));
  });

  test('in_use for a round counts users', () {
    final msg = deleteRefusalMessage('ce pointage', 409, {
      'code': 'in_use',
      'usage': {'users': 2},
    });
    expect(msg, contains('2 utilisateur(s)'));
  });

  test('other answers keep a clear message', () {
    expect(deleteRefusalMessage('cet emplacement', 403, {'code': 'admin_required'}), contains('administrateur'));
    expect(deleteRefusalMessage('cet emplacement', 404, null), contains('déjà été supprimé'));
    expect(deleteRefusalMessage('ce produit', 500, {'message': 'Server error'}), 'Impossible de supprimer ce produit (code 500) : Server error.');
    expect(deleteRefusalMessage('ce produit', 409, {'code': 'other'}), contains('code 409'));
  });
}
