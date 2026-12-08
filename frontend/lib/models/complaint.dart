enum ComplaintStatus {
  EN_ATTENTE,
  ACCEPTEE,
  REFUSEE,
}

extension ComplaintStatusExtension on ComplaintStatus {
  String get nameString {
    switch (this) {
      case ComplaintStatus.EN_ATTENTE:
        return 'EN_ATTENTE';
      case ComplaintStatus.ACCEPTEE:
        return 'ACCEPTEE';
      case ComplaintStatus.REFUSEE:
        return 'REFUSEE';
    }
  }

  String get displayName {
    switch (this) {
      case ComplaintStatus.EN_ATTENTE:
        return 'En attente';
      case ComplaintStatus.ACCEPTEE:
        return 'Acceptée';
      case ComplaintStatus.REFUSEE:
        return 'Refusée';
    }
  }

  static ComplaintStatus fromString(String status) {
    switch (status.toUpperCase()) {
      case 'ACCEPTEE':
      case 'ACCEPTED':
        return ComplaintStatus.ACCEPTEE;
      case 'REFUSEE':
      case 'REFUSED':
      case 'REJECTED':
        return ComplaintStatus.REFUSEE;
      case 'EN_ATTENTE':
      default:
        return ComplaintStatus.EN_ATTENTE;
    }
  }
}

class Complaint {
  final String idReclamation;
  final String idPresence;
  final String idSeance;
  final String uidEtudiant;
  final String? etudiantNom;
  final String? profNom;
  final DateTime? seanceDate;
  final String motif;
  final ComplaintStatus statut;
  final String? reponseProf;
  final DateTime dateCreation;

  Complaint({
    required this.idReclamation,
    required this.idPresence,
    required this.idSeance,
    required this.uidEtudiant,
    this.etudiantNom,
    this.profNom,
    this.seanceDate,
    required this.motif,
    required this.statut,
    this.reponseProf,
    required this.dateCreation,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      idReclamation: json['id_reclamation'] ?? '',
      idPresence: json['id_presence'] ?? '',
      idSeance: json['id_seance'] ?? '',
      uidEtudiant: json['uid_etudiant'] ?? '',
      etudiantNom: json['etudiant_nom'],
      profNom: json['prof_nom'],
      seanceDate: json['seance_date'] != null
          ? DateTime.tryParse(json['seance_date'].toString())
          : null,
      motif: json['motif'] ?? '',
      statut: ComplaintStatusExtension.fromString(json['statut'] ?? 'EN_ATTENTE'),
      reponseProf: json['reponse_prof'],
      dateCreation: json['date_creation'] != null
          ? DateTime.parse(json['date_creation'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_reclamation': idReclamation,
      'id_presence': idPresence,
      'id_seance': idSeance,
      'uid_etudiant': uidEtudiant,
      'etudiant_nom': etudiantNom,
      'prof_nom': profNom,
      'seance_date': seanceDate?.toIso8601String(),
      'motif': motif,
      'statut': statut.nameString,
      'reponse_prof': reponseProf,
      'date_creation': dateCreation.toIso8601String(),
    };
  }

  Complaint copyWith({
    String? idReclamation,
    String? idPresence,
    String? idSeance,
    String? uidEtudiant,
    String? etudiantNom,
    String? profNom,
    DateTime? seanceDate,
    String? motif,
    ComplaintStatus? statut,
    String? reponseProf,
    DateTime? dateCreation,
  }) {
    return Complaint(
      idReclamation: idReclamation ?? this.idReclamation,
      idPresence: idPresence ?? this.idPresence,
      idSeance: idSeance ?? this.idSeance,
      uidEtudiant: uidEtudiant ?? this.uidEtudiant,
      etudiantNom: etudiantNom ?? this.etudiantNom,
      profNom: profNom ?? this.profNom,
      seanceDate: seanceDate ?? this.seanceDate,
      motif: motif ?? this.motif,
      statut: statut ?? this.statut,
      reponseProf: reponseProf ?? this.reponseProf,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }
}
