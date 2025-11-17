import 'package:flutter/foundation.dart';
import '../models/pointage.dart';
import '../models/site.dart';
import '../services/api_service.dart';

class PointageProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Site> _sites = [];
  Map<String, dynamic>? _todayPointages;
  List<Pointage> _historique = [];
  bool _isLoading = false;
  String? _error;

  List<Site> get sites => _sites;
  Map<String, dynamic>? get todayPointages => _todayPointages;
  List<Pointage> get historique => _historique;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _sites = await _apiService.getSites();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPointage({
    required int siteId,
    required String type,
    double? latitude,
    double? longitude,
    String? qrCode,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.createPointage(
        siteId: siteId,
        type: type,
        latitude: latitude,
        longitude: longitude,
        qrCode: qrCode,
      );
      await loadTodayPointages();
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

  Future<void> loadTodayPointages() async {
    try {
      _todayPointages = await _apiService.getTodayPointages();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadHistorique({String? date, String? type}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _historique = await _apiService.getPointages(date: date, type: type);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Réinitialiser toutes les données (appelé lors du logout)
  void clear() {
    _sites = [];
    _todayPointages = null;
    _historique = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

