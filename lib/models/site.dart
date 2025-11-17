class Site {
  final int id;
  final int entrepriseId;
  final String nom;
  final String? adresse;
  final double? latitude;
  final double? longitude;
  final int radius;
  final String? qrCodePath;

  Site({
    required this.id,
    required this.entrepriseId,
    required this.nom,
    this.adresse,
    this.latitude,
    this.longitude,
    required this.radius,
    this.qrCodePath,
  });

  factory Site.fromJson(Map<String, dynamic> json) {
    return Site(
      id: json['id'],
      entrepriseId: json['entreprise_id'],
      nom: json['nom'],
      adresse: json['adresse'],
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      radius: json['radius'] ?? 50,
      qrCodePath: json['qr_code_path'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entreprise_id': entrepriseId,
      'nom': nom,
      'adresse': adresse,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'qr_code_path': qrCodePath,
    };
  }
}

