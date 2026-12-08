import 'package:invontaire_win/model/invontaire.dart';

class InvontaireFiltering {
  String? invFelPrdNo;
  String? invFelPrdNom;
  int? invFelLempNo;
  String? invFelLempNom;

  double? invFelP1;
  double? invFelP2;
  double? invFelDiff;

  List<Invontaire>? invFelListInvP1;
  List<Invontaire>? invFelListInvP2;

  InvontaireFiltering({
    this.invFelPrdNo,
    this.invFelPrdNom,
    this.invFelLempNo,
    this.invFelLempNom,
    this.invFelP1,
    this.invFelP2,
    this.invFelDiff,
    this.invFelListInvP1,
    this.invFelListInvP2,
  });

  InvontaireFiltering.fromInvontaires(List<Invontaire> invontaires) {
    if (invontaires.isEmpty) return;

    final Invontaire first = invontaires.first;

    invFelPrdNo = first.invPrdNo;
    invFelPrdNom = first.invPrdNom;
    invFelLempNo = first.invLempNo;
    invFelLempNom = first.invLempNom;

    invFelListInvP1 = invontaires.where((x) => x.invPntgNo == 1).toList()
      ..sort((a, b) => (a.invUsrNom ?? '').compareTo(b.invUsrNom ?? ''));
    invFelListInvP2 = invontaires.where((x) => x.invPntgNo == 2).toList()
      ..sort((a, b) => (a.invUsrNom ?? '').compareTo(b.invUsrNom ?? ''));

    invFelP1 = _sum(invFelListInvP1);
    invFelP2 = _sum(invFelListInvP2);

    // Calculate difference only if both values are available
    if (invFelP1 != null && invFelP2 != null) {
      invFelDiff = (invFelP1! - invFelP2!).abs();
    } else {
      invFelDiff = null;
    }
  }

  /// Date of the most recent counting line of this product (null if none dated).
  DateTime? get latestDate {
    DateTime? best;
    for (final x in [...?invFelListInvP1, ...?invFelListInvP2]) {
      final d = x.invDate;
      if (d != null && (best == null || d.isAfter(best))) best = d;
    }
    return best;
  }

  /// Table order: product with the most recent counting first; undated last.
  static int newestFirst(InvontaireFiltering a, InvontaireFiltering b) {
    final da = a.latestDate, db = b.latestDate;
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  }

  double? _sum(List<Invontaire>? list) {
    if (list == null || list.isEmpty) return null;
    return list.fold(0.0, (sum, item) => sum! + (item.invQte ?? 0));
  }
}
