enum UserRole {
  ADMIN,
  PROF,
  ETUDIANT,
}

extension UserRoleExtension on UserRole {
  String get nameString {
    switch (this) {
      case UserRole.ADMIN:
        return 'ADMIN';
      case UserRole.PROF:
        return 'PROF';
      case UserRole.ETUDIANT:
        return 'ETUDIANT';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.ADMIN:
        return 'Administrateur';
      case UserRole.PROF:
        return 'Professeur';
      case UserRole.ETUDIANT:
        return 'Étudiant';
    }
  }

  static UserRole fromString(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return UserRole.ADMIN;
      case 'PROF':
      case 'PROFESSEUR':
        return UserRole.PROF;
      case 'ETUDIANT':
      case 'STUDENT':
      default:
        return UserRole.ETUDIANT;
    }
  }
}

class AppUser {
  final String uid;
  final String nom;
  final String prenom;
  final String email;
  final UserRole role;
  final String? fcmToken;
  final String? avatarUrl;

  AppUser({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.role,
    this.fcmToken,
    this.avatarUrl,
  });

  String get fullName => '$prenom $nom';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      role: UserRoleExtension.fromString(json['role'] ?? 'ETUDIANT'),
      fcmToken: json['fcm_token'],
      avatarUrl: json['avatar_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role.nameString,
      'fcm_token': fcmToken,
      'avatar_url': avatarUrl,
    };
  }

  AppUser copyWith({
    String? uid,
    String? nom,
    String? prenom,
    String? email,
    UserRole? role,
    String? fcmToken,
    String? avatarUrl,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      role: role ?? this.role,
      fcmToken: fcmToken ?? this.fcmToken,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
