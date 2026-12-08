import 'package:flutter_test/flutter_test.dart';
import 'package:invontaire_win/model/invontaire.dart';
import 'package:invontaire_win/model/invontairefiltering.dart';
import 'package:invontaire_win/model/lemplacement.dart';
import 'package:invontaire_win/model/product.dart';

void main() {
  group('parseQte', () {
    test('accepts numbers, numeric strings and comma decimals', () {
      expect(parseQte(5), 5.0);
      expect(parseQte('2.5'), 2.5);
      expect(parseQte(' 3,75 '), 3.75);
    });

    test('returns null for null, empty or invalid input', () {
      expect(parseQte(null), isNull);
      expect(parseQte(''), isNull);
      expect(parseQte('abc'), isNull);
    });
  });

  test('formatQte uses the French format and drops trailing zeros', () {
    expect(formatQte(5.0), '5');
    expect(formatQte(2.5), '2,5');
    expect(formatQte(1.25), '1,25');
  });

  test('Product.fromJson maps API fields and tolerates missing ones', () {
    final p = Product.fromJson({'prd_no': 'A1', 'prd_nom': 'Vis', 'prdqr': 'QR1', 'prd_qte': '4'});
    expect(p.prdNo, 'A1');
    expect(p.prdNom, 'Vis');
    expect(p.prdQte, 4.0);

    final empty = Product.fromJson({});
    expect(empty.prdNo, '');
    expect(empty.prdQte, isNull);
  });

  test('Lemplacement.fromJson falls back to id', () {
    final l = Lemplacement.fromJson({'id': 7, 'lemp_nom': 'Dépôt'});
    expect(l.lempNo, 7);
    expect(l.toJson(), {'lemp_no': 7, 'lemp_nom': 'Dépôt'});
  });

  group('Invontaire.fromJson', () {
    test('uses inv_qte when numeric', () {
      expect(Invontaire.fromJson({'inv_qte': 12, 'inv_exp': '1+1'}).invQte, 12.0);
    });

    test('evaluates inv_exp when inv_qte is absent', () {
      final inv = Invontaire.fromJson({'inv_exp': '2*3+4', 'inv_date': '2026-01-15T10:00:00'});
      expect(inv.invQte, 10.0);
      expect(inv.invDate, DateTime(2026, 1, 15, 10));
    });

    test('invalid expression yields no quantity (null), never 0', () {
      expect(Invontaire.fromJson({'inv_exp': '2*('}).invQte, isNull, reason: 'invalid expression: no misleading 0');
      expect(Invontaire.fromJson({'inv_exp': '2,5*(4-1)'}).invQte, 7.5);
    });
  });

  test('InvontaireFiltering compares the two counting passes', () {
    Invontaire inv(int pass, String user, double qte) =>
        Invontaire(invPrdNo: 'A1', invPrdNom: 'Vis', invLempNo: 1, invPntgNo: pass, invUsrNom: user, invQte: qte);

    final f = InvontaireFiltering.fromInvontaires([inv(1, 'b', 3), inv(1, 'a', 2), inv(2, 'c', 4)]);
    expect(f.invFelP1, 5.0);
    expect(f.invFelP2, 4.0);
    expect(f.invFelDiff, 1.0);
    expect(f.invFelListInvP1!.first.invUsrNom, 'a');

    final onlyP1 = InvontaireFiltering.fromInvontaires([inv(1, 'a', 2)]);
    expect(onlyP1.invFelP2, isNull);
    expect(onlyP1.invFelDiff, isNull);
  });
}
