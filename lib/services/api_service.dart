import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/site.dart';
import '../models/pointage.dart';

class ApiService {
  // IMPORTANT: Pour les tests sur mobile, remplacez par l'IP de votre machine
  // Exemple: 'http://192.168.1.100:8000/api'
  // Pour l'émulateur Android: 'http://10.0.2.2:8000/api'
  static const String baseUrl = 'http://10.0.2.2:8000/api'; // Android Emulator
  // static const String baseUrl = 'http://192.168.1.10:8000/api'; // Téléphone physique - IP locale
  // static const String baseUrl = 'http://localhost:8000/api'; // Pour les tests web
  
  static const Duration _timeout = Duration(seconds: 30); // Timeout augmenté à 30 secondes
  
  String? _token;

  Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (includeAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }

  // Auth methods
  Future<Map<String, dynamic>> login(String? email, String? phone, String password) async {
    try {
      final headers = await _getHeaders(includeAuth: false);
      final body = {
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'password': password,
      };
      
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout, onTimeout: () {
            print('❌ [API] Timeout après ${_timeout.inSeconds} secondes');
            throw TimeoutException(
              'La connexion au serveur a pris trop de temps.',
              _timeout,
            );
          });
      
      print('📡 [API] Réponse reçue: Status ${response.statusCode}');
      print('📡 [API] Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');
      

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ [API] Connexion réussie');
        if (data.containsKey('token') && data.containsKey('user')) {
          await saveToken(data['token']);
          print('✅ [API] Token sauvegardé');
          return data;
        } else {
          print('❌ [API] Réponse invalide: token ou user manquant');
          print('❌ [API] Data keys: ${data.keys.toList()}');
          throw Exception('Réponse invalide du serveur: token ou user manquant');
        }
      } else {
        print('❌ [API] Erreur HTTP: ${response.statusCode}');
        print('❌ [API] Body complet: ${response.body}');
        try {
          final error = jsonDecode(response.body);
          String errorMessage = 'Erreur de connexion';
          
          if (error is Map<String, dynamic>) {
            if (error.containsKey('message')) {
              errorMessage = error['message'];
            } else if (error.containsKey('errors')) {
              final errors = error['errors'] as Map<String, dynamic>;
              final firstError = errors.values.first;
              if (firstError is List && firstError.isNotEmpty) {
                errorMessage = firstError[0];
              }
            }
          }
          
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception && !(e is FormatException)) rethrow;
          throw Exception('Erreur de connexion (${response.statusCode}): ${response.body}');
        }
      }
    } on TimeoutException catch (e) {
      print('❌ [API] TimeoutException capturée: $e');
      throw Exception('Timeout: La connexion au serveur a pris trop de temps.\n\nVérifiez que:\n1. Le serveur Laravel est démarré: php artisan serve --host=0.0.0.0 --port=8000\n2. L\'URL $baseUrl est correcte\n3. Pour un appareil physique, utilisez l\'IP de votre machine au lieu de 10.0.2.2\n4. Votre connexion Internet fonctionne');
    } on SocketException catch (e) {
      print('❌ [API] SocketException capturée: ${e.message}');
      print('❌ [API] OS Error: ${e.osError}');
      throw Exception('Impossible de se connecter au serveur.\n\nVérifiez que:\n1. Le serveur Laravel est démarré\n2. L\'URL $baseUrl est correcte\n3. Pour un appareil physique, utilisez l\'IP de votre machine (ex: http://192.168.1.XXX:8000/api)\n4. Le firewall n\'bloque pas le port 8000');
    } catch (e) {
      print('❌ [API] Exception inconnue capturée: $e');
      print('❌ [API] Type: ${e.runtimeType}');
      if (e is TimeoutException) rethrow;
      if (e is SocketException) rethrow;
      if (e is Exception) rethrow;
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<Map<String, dynamic>> register(String name, String? email, String? phone, String password) async {
    // Vérifier qu'au moins email ou phone est fourni
    if ((email == null || email.isEmpty) && (phone == null || phone.isEmpty)) {
      throw Exception('Veuillez fournir un email ou un numéro de téléphone');
    }

    try {
      final headers = await _getHeaders(includeAuth: false);
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: headers,
            body: jsonEncode({
              'name': name,
              if (email != null && email.isNotEmpty) 'email': email,
              if (phone != null && phone.isNotEmpty) 'phone': phone,
              'password': password,
            }),
          )
          .timeout(_timeout, onTimeout: () {
            throw TimeoutException(
              'La connexion au serveur a pris trop de temps. Vérifiez votre connexion Internet et que le serveur est démarré.',
              _timeout,
            );
          });

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await saveToken(data['token']);
        return data;
      } else {
        try {
          final error = jsonDecode(response.body);
          String errorMessage = 'Erreur lors de l\'inscription';
          
          if (error is Map<String, dynamic>) {
            // Gérer les erreurs de validation Laravel
            if (error.containsKey('message')) {
              errorMessage = error['message'];
            } else if (error.containsKey('errors')) {
              final errors = error['errors'] as Map<String, dynamic>;
              final firstError = errors.values.first;
              if (firstError is List && firstError.isNotEmpty) {
                errorMessage = firstError[0];
              }
            }
          }
          
          throw Exception(errorMessage);
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Erreur lors de l\'inscription: ${response.body}');
        }
      }
    } on TimeoutException catch (e) {
      throw Exception('Timeout: La connexion au serveur a pris trop de temps.\n\nVérifiez que:\n1. Le serveur Laravel est démarré: php artisan serve --host=0.0.0.0 --port=8000\n2. L\'URL $baseUrl est correcte\n3. Pour un appareil physique, utilisez l\'IP de votre machine au lieu de 10.0.2.2\n4. Votre connexion Internet fonctionne');
    } on SocketException catch (e) {
      throw Exception('Impossible de se connecter au serveur.\n\nVérifiez que:\n1. Le serveur Laravel est démarré\n2. L\'URL $baseUrl est correcte\n3. Pour un appareil physique, utilisez l\'IP de votre machine (ex: http://192.168.1.XXX:8000/api)\n4. Le firewall n\'bloque pas le port 8000');
    } catch (e) {
      if (e is TimeoutException) rethrow;
      if (e is SocketException) rethrow;
      if (e is Exception) rethrow;
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      final headers = await _getHeaders();
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: headers,
      );
    }
    await clearToken();
  }

  Future<User> getMe() async {
    // Vérifier d'abord si un token existe en local
    final token = await getToken();
    if (token == null) {
      throw Exception('Aucun token d\'authentification');
    }
    
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/me'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur lors de la récupération du profil');
    }
  }

  // Site methods
  Future<List<Site>> getSites() async {
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/sites'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Site.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des sites');
    }
  }

  // Pointage methods
  Future<Pointage> createPointage({
    required int siteId,
    required String type,
    double? latitude,
    double? longitude,
    String? qrCode,
  }) async {
    final headers = await _getHeaders();
    final response = await http
        .post(
          Uri.parse('$baseUrl/pointages'),
          headers: headers,
          body: jsonEncode({
            'site_id': siteId,
            'type': type,
            if (latitude != null) 'latitude': latitude,
            if (longitude != null) 'longitude': longitude,
            if (qrCode != null) 'qr_code': qrCode,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Pointage.fromJson(data['pointage']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Erreur lors du pointage');
    }
  }

  Future<Map<String, dynamic>> getTodayPointages() async {
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/pointages/today'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la récupération des pointages');
    }
  }

  Future<List<Pointage>> getPointages({String? date, String? type}) async {
    final queryParams = <String, String>{};
    if (date != null) queryParams['date'] = date;
    if (type != null) queryParams['type'] = type;

    final uri = Uri.parse('$baseUrl/pointages').replace(queryParameters: queryParams);
    final headers = await _getHeaders();
    final response = await http
        .get(
          uri,
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Laravel pagination retourne les données dans 'data'
      // Si c'est une pagination, utiliser data['data'], sinon utiliser data directement
      List<dynamic> pointagesList;
      if (data is Map && data.containsKey('data')) {
        pointagesList = data['data'] as List<dynamic>;
      } else if (data is List) {
        pointagesList = data;
      } else {
        pointagesList = [];
      }
      
      return pointagesList.map((json) => Pointage.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération de l\'historique (${response.statusCode})');
    }
  }

  // ========== MANAGER/ADMIN METHODS ==========

  /// Get dashboard data (stats, presents, absents, retards)
  Future<Map<String, dynamic>> getDashboard() async {
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/dashboard'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la récupération du dashboard (${response.statusCode})');
    }
  }

  /// Get daily report
  Future<Map<String, dynamic>> getDailyReport({String? date}) async {
    final queryParams = <String, String>{};
    if (date != null) queryParams['date'] = date;

    final uri = Uri.parse('$baseUrl/dashboard/daily-report').replace(queryParameters: queryParams);
    final headers = await _getHeaders();
    final response = await http
        .get(
          uri,
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la récupération du rapport (${response.statusCode})');
    }
  }

  /// Get all employees
  Future<List<User>> getEmployees() async {
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/entreprise/employees'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } else {
      throw Exception('Erreur lors de la récupération des employés (${response.statusCode})');
    }
  }

  /// Add a new employee
  Future<User> addEmployee({
    required String name,
    String? email,
    String? phone,
    required String password,
  }) async {
    final headers = await _getHeaders();
    final body = {
      'name': name,
      if (email != null && email.isNotEmpty) 'email': email,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'password': password,
    };

    final response = await http
        .post(
          Uri.parse('$baseUrl/entreprise/employees'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return User.fromJson(data['employee']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Erreur lors de l\'ajout de l\'employé');
    }
  }

  /// Update an employee
  Future<User> updateEmployee({
    required int id,
    String? name,
    String? email,
    String? phone,
    String? password,
  }) async {
    final headers = await _getHeaders();
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (password != null && password.isNotEmpty) body['password'] = password;

    final response = await http
        .put(
          Uri.parse('$baseUrl/entreprise/employees/$id'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return User.fromJson(data['employee']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Erreur lors de la modification de l\'employé');
    }
  }

  /// Delete an employee
  Future<void> deleteEmployee(int id) async {
    final headers = await _getHeaders();
    final response = await http
        .delete(
          Uri.parse('$baseUrl/entreprise/employees/$id'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Erreur lors de la suppression de l\'employé');
    }
  }

  // ========== ADMIN METHODS ==========

  /// Get entreprise info
  Future<Map<String, dynamic>> getEntreprise() async {
    final headers = await _getHeaders();
    final response = await http
        .get(
          Uri.parse('$baseUrl/entreprise'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la récupération de l\'entreprise (${response.statusCode})');
    }
  }

  /// Update entreprise (admin only)
  Future<Map<String, dynamic>> updateEntreprise({
    String? name,
    String? adresse,
    String? heureArrivee,
    int? toleranceRetard,
  }) async {
    final headers = await _getHeaders();
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (adresse != null) body['adresse'] = adresse;
    if (heureArrivee != null) body['heure_arrivee'] = heureArrivee;
    if (toleranceRetard != null) body['tolerance_retard'] = toleranceRetard;

    final response = await http
        .put(
          Uri.parse('$baseUrl/entreprise'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la mise à jour de l\'entreprise (${response.statusCode})');
    }
  }

  /// Create a new site
  Future<Site> createSite({
    required String nom,
    String? adresse,
    double? latitude,
    double? longitude,
    int? radius,
  }) async {
    final headers = await _getHeaders();
    final body = {
      'nom': nom,
      if (adresse != null) 'adresse': adresse,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
    };

    final response = await http
        .post(
          Uri.parse('$baseUrl/sites'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Site.fromJson(data['site']);
    } else {
      throw Exception('Erreur lors de la création du site (${response.statusCode})');
    }
  }

  /// Update a site
  Future<Site> updateSite(
    int siteId, {
    String? nom,
    String? adresse,
    double? latitude,
    double? longitude,
    int? radius,
  }) async {
    final headers = await _getHeaders();
    final body = <String, dynamic>{};
    if (nom != null) body['nom'] = nom;
    if (adresse != null) body['adresse'] = adresse;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (radius != null) body['radius'] = radius;

    final response = await http
        .put(
          Uri.parse('$baseUrl/sites/$siteId'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Site.fromJson(data['site']);
    } else {
      throw Exception('Erreur lors de la mise à jour du site (${response.statusCode})');
    }
  }

  /// Delete a site
  Future<void> deleteSite(int siteId) async {
    final headers = await _getHeaders();
    final response = await http
        .delete(
          Uri.parse('$baseUrl/sites/$siteId'),
          headers: headers,
        )
        .timeout(_timeout);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression du site (${response.statusCode})');
    }
  }
}

