import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String? email, String? phone, String password) async {
    print('🔐 [AuthProvider] login() appelé');
    print('🔐 [AuthProvider] Email: ${email ?? "null"}');
    print('🔐 [AuthProvider] Phone: ${phone ?? "null"}');
    print('🔐 [AuthProvider] Password: ${password.isNotEmpty ? "***" : "vide"}');
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Vérifier que les identifiants sont valides
      if (password.isEmpty) {
        print('❌ [AuthProvider] Mot de passe vide');
        _error = 'Le mot de passe est requis';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if ((email == null || email.isEmpty) && (phone == null || phone.isEmpty)) {
        print('❌ [AuthProvider] Email et téléphone vides');
        _error = 'Veuillez fournir un email ou un numéro de téléphone';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print('✅ [AuthProvider] Validation OK, appel de _apiService.login()...');
      final response = await _apiService.login(email, phone, password);
      print('✅ [AuthProvider] Réponse reçue de _apiService.login()');
      
      if (response.containsKey('user') && response.containsKey('token')) {
        _user = User.fromJson(response['user']);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Réponse invalide du serveur';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ [AuthProvider] Exception capturée: $e');
      print('❌ [AuthProvider] Type: ${e.runtimeType}');
      // Extraire le message d'erreur de manière plus propre
      String errorMessage = 'Erreur de connexion';
      if (e is Exception) {
        final errorStr = e.toString();
        // Enlever "Exception: " du début si présent
        if (errorStr.startsWith('Exception: ')) {
          errorMessage = errorStr.substring(11);
        } else {
          errorMessage = errorStr;
        }
      } else {
        errorMessage = e.toString();
      }
      
      print('❌ [AuthProvider] Message d\'erreur final: $errorMessage');
      _error = errorMessage;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Ignore logout errors
    }
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<bool> register(String name, String? email, String? phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(name, email, phone, password);
      _user = User.fromJson(response['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadUser() async {
    // Vérifier d'abord si un token existe en local
    final token = await _apiService.getToken();
    if (token == null) {
      _isLoading = false;
      _user = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _user = await _apiService.getMe();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _user = null;
      // Si l'erreur est due à un token invalide, le supprimer
      if (e.toString().contains('token') || e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        await _apiService.clearToken();
      }
      notifyListeners();
    }
  }
}

