import 'package:invontaire_win/model/product.dart';

class ProductsImport {
  String? message;
  List<Reason>? success;
  List<Reason>? skipped;
  // List<Reason>? skipped;
  List<Reason>? failed;

  ProductsImport({this.message, this.success, this.skipped, this.failed});

  ProductsImport.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['success'] != null) {
      for (Map<String, dynamic> v in (json['success'] as List<dynamic>)) {
        success!.add(Reason.fromJson(v));
      }
    }
    if (json['skipped'] != null) {
      for (Map<String, dynamic> v in (json['skipped'] as List<dynamic>)) {
        skipped!.add(Reason.fromJson(v));
      }
    }
    if (json['failed'] != null) {
      for (Map<String, dynamic> v in (json['failed'] as List<dynamic>)) {
        failed!.add(Reason.fromJson(v));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (success != null) {
      data['success'] = success!.map((v) => v.toJson()).toList();
    }
    if (skipped != null) {
      data['skipped'] = skipped!.map((v) => v.toJson()).toList();
    }
    if (failed != null) {
      data['failed'] = failed!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Reason {
  String? status;
  String? prdNo;
  String? prdNom;
  double? prdQte;
  String? prdBarcode;
  String? reason;

  Reason({this.status, this.prdNo, this.prdNom, this.prdQte, this.prdBarcode, this.reason});

  Reason.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    prdNo = json['prd_no'];
    prdNom = json['prd_nom'];
    prdQte = parseQte(json['prd_qte']);
    prdBarcode = json['prd_barcode']?.toString();
    reason = json['reason'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['prd_no'] = prdNo;
    data['prd_nom'] = prdNom;
    data['prd_qte'] = prdQte;
    data['prd_barcode'] = prdBarcode;
    data['reason'] = reason;
    return data;
  }
}
