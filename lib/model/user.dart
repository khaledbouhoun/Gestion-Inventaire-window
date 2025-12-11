class User {
  int? usrNo;
  String usrNom;
  String usrPas;
  int? usrPntg;
  int? usrLemp;
  String? rememberToken;

  User({this.usrNo, required this.usrNom, required this.usrPas, this.usrPntg, this.usrLemp, this.rememberToken});

  // Convert JSON to User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      usrNo: json['usr_no'] ?? json['id'],
      usrNom: json['usr_nom'] ?? '',
      usrPas: json['usr_pas'] ?? '',
      usrPntg: json['usr_pntg'],
      usrLemp: json['usr_lemp'],
      rememberToken: json['remember_token'],
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'usr_no': usrNo,
      'usr_nom': usrNom,
      'usr_pas': usrPas,
      'usr_pntg': usrPntg,
      'usr_lemp': usrLemp,
      'remember_token': rememberToken,
    };
  }

  @override
  String toString() => 'User(usrNo: $usrNo, usrNom: $usrNom, usrPntg: $usrPntg, usrLemp: $usrLemp)';
}
