import 'site.dart';
import 'user.dart';

class Pointage {
  final int id;
  final int userId;
  final int siteId;
  final String type; // 'arrivee' or 'depart'
  final double? latitude;
  final double? longitude;
  final DateTime heure;
  final bool isLate;
  final Site? site;
  final User? user; // Pour les managers qui voient les pointages de leur équipe

  Pointage({
    required this.id,
    required this.userId,
    required this.siteId,
    required this.type,
    this.latitude,
    this.longitude,
    required this.heure,
    required this.isLate,
    this.site,
    this.user,
  });

  factory Pointage.fromJson(Map<String, dynamic> json) {
    // Parser la date/heure - peut être en format ISO ou autre
    DateTime heure;
    try {
      if (json['heure'] is String) {
        heure = DateTime.parse(json['heure']);
      } else if (json['heure'] is Map) {
        // Si c'est un objet date Laravel
        final dateStr = json['heure']['date'] ?? json['heure'].toString();
        heure = DateTime.parse(dateStr);
      } else {
        // Fallback
        heure = DateTime.now();
      }
    } catch (e) {
      heure = DateTime.now();
    }
    
    return Pointage(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      siteId: json['site_id'] is int ? json['site_id'] : int.parse(json['site_id'].toString()),
      type: json['type'],
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      heure: heure,
      isLate: json['is_late'] == 1 || json['is_late'] == true || (json['is_late'] is String && json['is_late'] == '1'),
      site: json['site'] != null ? Site.fromJson(json['site'] is Map ? json['site'] : json['site'] as Map<String, dynamic>) : null,
      user: json['user'] != null ? User.fromJson(json['user'] is Map ? json['user'] : json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'site_id': siteId,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'heure': heure.toIso8601String(),
      'is_late': isLate,
      'site': site?.toJson(),
    };
  }
}

