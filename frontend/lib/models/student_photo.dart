class StudentPhoto {
  final String idPhoto;
  final String uidEtudiant;
  final String storagePath;
  final List<double> embedding;
  final DateTime? createdAt;

  StudentPhoto({
    required this.idPhoto,
    required this.uidEtudiant,
    required this.storagePath,
    required this.embedding,
    this.createdAt,
  });

  factory StudentPhoto.fromJson(Map<String, dynamic> json) {
    return StudentPhoto(
      idPhoto: json['id_photo'] ?? '',
      uidEtudiant: json['uid_etudiant'] ?? '',
      storagePath: json['storage_path'] ?? '',
      embedding: (json['embedding'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_photo': idPhoto,
      'uid_etudiant': uidEtudiant,
      'storage_path': storagePath,
      'embedding': embedding,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
