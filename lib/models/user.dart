class User {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String role;
  final int? entrepriseId;
  final Entreprise? entreprise;

  User({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    required this.role,
    this.entrepriseId,
    this.entreprise,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      role: json['role'],
      entrepriseId: json['entreprise_id'],
      entreprise: json['entreprise'] != null
          ? Entreprise.fromJson(json['entreprise'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'entreprise_id': entrepriseId,
      'entreprise': entreprise?.toJson(),
    };
  }
}

class Entreprise {
  final int id;
  final String name;
  final String? adresse;
  final String heureArrivee;
  final int toleranceRetard;

  Entreprise({
    required this.id,
    required this.name,
    this.adresse,
    required this.heureArrivee,
    required this.toleranceRetard,
  });

  factory Entreprise.fromJson(Map<String, dynamic> json) {
    return Entreprise(
      id: json['id'],
      name: json['name'],
      adresse: json['adresse'],
      heureArrivee: json['heure_arrivee'] ?? '09:00:00',
      toleranceRetard: json['tolerance_retard'] ?? 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'adresse': adresse,
      'heure_arrivee': heureArrivee,
      'tolerance_retard': toleranceRetard,
    };
  }
}

