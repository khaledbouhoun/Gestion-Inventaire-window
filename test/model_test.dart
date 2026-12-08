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

  test('tables list the newest counting first, undated last', () {
    Invontaire line(int no, String? date, {String prd = 'P', int pntg = 1}) =>
        Invontaire(invNo: no, invPrdNo: prd, invPntgNo: pntg, invQte: 1, invDate: date == null ? null : DateTime.parse(date));

    final lines = [line(1, '2026-12-01 08:00'), line(2, null), line(3, '2026-12-05 09:00'), line(4, '2026-12-05 09:00')]
      ..sort(Invontaire.newestFirst);
    expect(lines.map((x) => x.invNo), [4, 3, 1, 2]);

    final old = InvontaireFiltering.fromInvontaires([line(1, '2026-11-01 10:00', prd: 'A')]);
    final recent = InvontaireFiltering.fromInvontaires(
        [line(2, '2026-11-02 10:00', prd: 'B'), line(3, '2026-12-07 10:00', prd: 'B', pntg: 2)]);
    final undated = InvontaireFiltering.fromInvontaires([line(4, null, prd: 'C')]);
    final rows = [undated, old, recent]..sort(InvontaireFiltering.newestFirst);
    expect(rows.map((x) => x.invFelPrdNo), ['B', 'A', 'C']);
  });
}
