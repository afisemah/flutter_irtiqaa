// providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;
  Map<String, dynamic>? _userData;
  String? _errorMessage;
  bool _hasInternet = true;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get userData => _userData;
  String? get errorMessage => _errorMessage;
  bool get hasInternet => _hasInternet;

  // ===============================
  // INITIALISATION COMPLÈTE
  // ===============================

  Future<void> initializeApp() async {
    _setLoading(true);

    try {
      // 1. Vérifier la connectivité
      await _checkConnectivity();

      // 2. Vérifier l'authentification
      if (_hasInternet) {
        await checkAuthStatus();
      }

    } catch (e) {
      _setError('Erreur d\'initialisation: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // ===============================
  // VÉRIFICATION CONNECTIVITÉ
  // ===============================

  Future<void> _checkConnectivity() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      _hasInternet = connectivityResult != ConnectivityResult.none;

      if (!_hasInternet) {
        _setError('Aucune connexion internet');
      } else {
        _clearError();
      }

      notifyListeners();
    } catch (e) {
      print('Erreur de vérification de connectivité: $e');
      _hasInternet = false;
    }
  }

  // ===============================
  // AUTHENTIFICATION
  // ===============================

  Future<void> checkAuthStatus() async {
    try {
      _clearError();

      final isAuth = await AuthService.isAuthenticated();
      if (isAuth) {
        _userData = await AuthService.getProfile();
        _isAuthenticated = _userData != null;
      } else {
        _isAuthenticated = false;
        _userData = null;
      }

      notifyListeners();
    } catch (e) {
      _setError('Erreur de vérification d\'authentification');
      _isAuthenticated = false;
      _userData = null;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    if (!_hasInternet) {
      _setError('Aucune connexion internet');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final result = await AuthService.login(email, password);

      if (result['success'] == true) {
        _userData = result['data']?['user'];
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        _setError(result['message'] ?? 'Erreur de connexion');
        return false;
      }
    } catch (e) {
      _setError('Erreur de connexion: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(String name, String email, String password) async {
    if (!_hasInternet) {
      _setError('Aucune connexion internet');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      final result = await AuthService.register(name, email, password);

      if (result['success'] == true) {
        // Après inscription, connecter automatiquement
        return await login(email, password);
      } else {
        _setError(result['message'] ?? 'Erreur d\'inscription');
        return false;
      }
    } catch (e) {
      _setError('Erreur d\'inscription: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);

    try {
      await AuthService.logout();
    } catch (e) {
      print('Erreur lors de la déconnexion: $e');
    }

    _isAuthenticated = false;
    _userData = null;
    _clearError();
    _setLoading(false);
    notifyListeners();
  }

  // ===============================
  // MÉTHODES PRIVÉES
  // ===============================

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ===============================
  // SURVEILLANCE DE LA CONNECTIVITÉ
  // ===============================

  void startConnectivityMonitoring() {
    Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      final wasConnected = _hasInternet;
      _hasInternet = result != ConnectivityResult.none;

      if (!wasConnected && _hasInternet) {
        // Reconnexion détectée
        _clearError();
        if (!_isAuthenticated) {
          checkAuthStatus();
        }
      } else if (wasConnected && !_hasInternet) {
        // Perte de connexion
        _setError('Connexion internet perdue');
      }

      notifyListeners();
    });
  }
}