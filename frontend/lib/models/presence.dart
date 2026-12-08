enum PresenceStatus {
  PRESENT,
  ABSENT,
  A_VERIFIER,
}

extension PresenceStatusExtension on PresenceStatus {
  String get nameString {
    switch (this) {
      case PresenceStatus.PRESENT:
        return 'PRESENT';
      case PresenceStatus.ABSENT:
        return 'ABSENT';
      case PresenceStatus.A_VERIFIER:
        return 'A_VERIFIER';
    }
  }

  String get displayName {
    switch (this) {
      case PresenceStatus.PRESENT:
        return 'Présent';
      case PresenceStatus.ABSENT:
        return 'Absent';
      case PresenceStatus.A_VERIFIER:
        return 'À vérifier';
    }
  }

  static PresenceStatus fromString(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return PresenceStatus.PRESENT;
      case 'A_VERIFIER':
        return PresenceStatus.A_VERIFIER;
      case 'ABSENT':
      default:
        return PresenceStatus.ABSENT;
    }
  }
}

enum PresenceMethod {
  AUTO,
  MANUEL,
}

extension PresenceMethodExtension on PresenceMethod {
  String get nameString {
    switch (this) {
      case PresenceMethod.AUTO:
        return 'AUTO';
      case PresenceMethod.MANUEL:
        return 'MANUEL';
    }
  }

  static PresenceMethod fromString(String method) {
    switch (method.toUpperCase()) {
      case 'MANUEL':
        return PresenceMethod.MANUEL;
      case 'AUTO':
      default:
        return PresenceMethod.AUTO;
    }
  }
}

class Presence {
  final String idPresence;
  final String idSeance;
  final String uidEtudiant;
  final String? etudiantNom;
  final String? etudiantPrenom;
  final PresenceStatus statut;
  final PresenceMethod methode;
  final double scoreConfiance;

  Presence({
    required this.idPresence,
    required this.idSeance,
    required this.uidEtudiant,
    this.etudiantNom,
    this.etudiantPrenom,
    required this.statut,
    required this.methode,
    required this.scoreConfiance,
  });

  String get studentFullName =>
      (etudiantPrenom != null && etudiantNom != null)
          ? '$etudiantPrenom $etudiantNom'
          : uidEtudiant;

  factory Presence.fromJson(Map<String, dynamic> json) {
    return Presence(
      idPresence: json['id_presence'] ?? '',
      idSeance: json['id_seance'] ?? '',
      uidEtudiant: json['uid_etudiant'] ?? '',
      etudiantNom: json['etudiant_nom'],
      etudiantPrenom: json['etudiant_prenom'],
      statut: PresenceStatusExtension.fromString(json['statut'] ?? 'ABSENT'),
      methode: PresenceMethodExtension.fromString(json['methode'] ?? 'AUTO'),
      scoreConfiance: (json['score_confiance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_presence': idPresence,
      'id_seance': idSeance,
      'uid_etudiant': uidEtudiant,
      'etudiant_nom': etudiantNom,
      'etudiant_prenom': etudiantPrenom,
      'statut': statut.nameString,
      'methode': methode.nameString,
      'score_confiance': scoreConfiance,
    };
  }

  Presence copyWith({
    String? idPresence,
    String? idSeance,
    String? uidEtudiant,
    String? etudiantNom,
    String? etudiantPrenom,
    PresenceStatus? statut,
    PresenceMethod? methode,
    double? scoreConfiance,
  }) {
    return Presence(
      idPresence: idPresence ?? this.idPresence,
      idSeance: idSeance ?? this.idSeance,
      uidEtudiant: uidEtudiant ?? this.uidEtudiant,
      etudiantNom: etudiantNom ?? this.etudiantNom,
      etudiantPrenom: etudiantPrenom ?? this.etudiantPrenom,
      statut: statut ?? this.statut,
      methode: methode ?? this.methode,
      scoreConfiance: scoreConfiance ?? this.scoreConfiance,
    );
  }
}
