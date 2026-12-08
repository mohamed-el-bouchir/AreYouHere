class AppNotification {
  final String idNotification;
  final String uidUtilisateur;
  final String message;
  final bool lue;
  final DateTime dateCreation;
  final String? type; // 'ABSENCE', 'RECLAMATION_ACCEPTED', 'RECLAMATION_REFUSED'

  AppNotification({
    required this.idNotification,
    required this.uidUtilisateur,
    required this.message,
    required this.lue,
    required this.dateCreation,
    this.type,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      idNotification: json['id_notification'] ?? '',
      uidUtilisateur: json['uid_utilisateur'] ?? '',
      message: json['message'] ?? '',
      lue: json['lue'] ?? false,
      dateCreation: json['date_creation'] != null
          ? DateTime.parse(json['date_creation'])
          : DateTime.now(),
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_notification': idNotification,
      'uid_utilisateur': uidUtilisateur,
      'message': message,
      'lue': lue,
      'date_creation': dateCreation.toIso8601String(),
      'type': type,
    };
  }

  AppNotification copyWith({
    String? idNotification,
    String? uidUtilisateur,
    String? message,
    bool? lue,
    DateTime? dateCreation,
    String? type,
  }) {
    return AppNotification(
      idNotification: idNotification ?? this.idNotification,
      uidUtilisateur: uidUtilisateur ?? this.uidUtilisateur,
      message: message ?? this.message,
      lue: lue ?? this.lue,
      dateCreation: dateCreation ?? this.dateCreation,
      type: type ?? this.type,
    );
  }
}
