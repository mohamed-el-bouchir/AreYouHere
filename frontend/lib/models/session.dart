enum SessionStatus {
  EN_COURS,
  TERMINEE,
}

extension SessionStatusExtension on SessionStatus {
  String get nameString {
    switch (this) {
      case SessionStatus.EN_COURS:
        return 'EN_COURS';
      case SessionStatus.TERMINEE:
        return 'TERMINEE';
    }
  }

  String get displayName {
    switch (this) {
      case SessionStatus.EN_COURS:
        return 'En cours';
      case SessionStatus.TERMINEE:
        return 'Clôturée';
    }
  }

  static SessionStatus fromString(String status) {
    switch (status.toUpperCase()) {
      case 'EN_COURS':
        return SessionStatus.EN_COURS;
      case 'TERMINEE':
      default:
        return SessionStatus.TERMINEE;
    }
  }
}

class AttendanceSession {
  final String idSeance;
  final String uidProf;
  final String? profNom;
  final DateTime dateHeureClient;
  final DateTime dateHeureServeur;
  final SessionStatus statut;
  final String? title;

  AttendanceSession({
    required this.idSeance,
    required this.uidProf,
    this.profNom,
    required this.dateHeureClient,
    required this.dateHeureServeur,
    required this.statut,
    this.title,
  });

  factory AttendanceSession.fromJson(Map<String, dynamic> json) {
    return AttendanceSession(
      idSeance: json['id_seance'] ?? '',
      uidProf: json['uid_prof'] ?? '',
      profNom: json['prof_nom'],
      dateHeureClient: json['date_heure_client'] != null
          ? DateTime.parse(json['date_heure_client'])
          : DateTime.now(),
      dateHeureServeur: json['date_heure_serveur'] != null
          ? DateTime.parse(json['date_heure_serveur'])
          : DateTime.now(),
      statut: SessionStatusExtension.fromString(json['statut'] ?? 'EN_COURS'),
      title: json['title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_seance': idSeance,
      'uid_prof': uidProf,
      'prof_nom': profNom,
      'date_heure_client': dateHeureClient.toIso8601String(),
      'date_heure_serveur': dateHeureServeur.toIso8601String(),
      'statut': statut.nameString,
      'title': title,
    };
  }

  AttendanceSession copyWith({
    String? idSeance,
    String? uidProf,
    String? profNom,
    DateTime? dateHeureClient,
    DateTime? dateHeureServeur,
    SessionStatus? statut,
    String? title,
  }) {
    return AttendanceSession(
      idSeance: idSeance ?? this.idSeance,
      uidProf: uidProf ?? this.uidProf,
      profNom: profNom ?? this.profNom,
      dateHeureClient: dateHeureClient ?? this.dateHeureClient,
      dateHeureServeur: dateHeureServeur ?? this.dateHeureServeur,
      statut: statut ?? this.statut,
      title: title ?? this.title,
    );
  }
}
