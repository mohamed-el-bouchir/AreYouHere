class Assignment {
  final String idAffectation;
  final String uidProf;
  final String uidEtudiant;

  Assignment({
    required this.idAffectation,
    required this.uidProf,
    required this.uidEtudiant,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      idAffectation: json['id_affectation'] ?? '',
      uidProf: json['uid_prof'] ?? '',
      uidEtudiant: json['uid_etudiant'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_affectation': idAffectation,
      'uid_prof': uidProf,
      'uid_etudiant': uidEtudiant,
    };
  }
}
