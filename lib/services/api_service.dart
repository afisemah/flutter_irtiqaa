// services/api_service.dart
// Point d'entrée principal qui exporte tous les services

export 'base_api_service.dart';
export 'auth_service.dart';
export 'cache_service.dart';
export 'dashboard_service.dart';
export 'data_service.dart';
export 'lessons_service.dart';



// Imports nécessaires pour la classe ApiService
import 'base_api_service.dart';
import 'auth_service.dart';
import 'cache_service.dart';
import 'dashboard_service.dart';
import 'data_service.dart';
import 'lessons_service.dart';

/// Classe principale ApiService pour la compatibilité avec l'ancien code
class ApiService {

  // ===============================
  // DÉLÉGATION VERS LES SERVICES SPÉCIALISÉS
  // ===============================

  // Auth methods
  static Future<Map<String, dynamic>?> register(String name, String email, String password) =>
      AuthService.register(name, email, password);

  static Future<Map<String, dynamic>?> login(String email, String password) =>
      AuthService.login(email, password);

  static Future<bool> logout() => AuthService.logout();

  static Future<Map<String, dynamic>?> getProfile() => AuthService.getProfile();

  static Future<bool> isAuthenticated() => AuthService.isAuthenticated();

  // Dashboard methods
  static Future<Map<String, dynamic>?> getDashboardData() =>
      DashboardService.getDashboardData();

  static Future<Map<String, dynamic>?> getDashboardDataWithCache() =>
      DashboardService.getDashboardDataWithCache();

  // Data methods
  static Future<Map<String, dynamic>?> getBatches() => DataService.getBatches();

  static Future<Map<String, dynamic>?> getSessions() => DataService.getSessions();

  static Future<Map<String, dynamic>?> getIndividualTrainings() =>
      DataService.getIndividualTrainings();

  // Lessons methods
  static Future<Map<String, dynamic>?> getTodayLessons() =>
      LessonsService.getTodayLessons();

  static Future<Map<String, dynamic>?> getTodayLessonsWithCache() =>
      LessonsService.getTodayLessonsWithCache();

  static Future<Map<String, dynamic>?> getTodayPageData() =>
      DashboardService.getTodayPageData();

  static Future<Map<String, dynamic>?> getTodayCourse() =>
      LessonsService.getTodayCourse();

  // Enrollment methods
  static Future<bool> enrollInSession(String sessionId) =>
      DataService.enrollInSessionSimple(sessionId);

  static Future<bool> unenrollFromSession(String sessionId) =>
      DataService.unenrollFromSessionSimple(sessionId);

  // Cache methods
  static Future<void> clearCache() => CacheService.clearAllCache();

  // Utility methods
  static Future<bool> checkConnection() => BaseApiService.checkConnection();

  // Simple methods for compatibility
  static Future<bool> registerSimple(String name, String email, String password) =>
      AuthService.registerSimple(name, email, password);

  static Future<bool> loginSimple(String email, String password) =>
      AuthService.loginSimple(email, email);

  // ===============================
  // MÉTHODES SUPPLÉMENTAIRES UTILES
  // ===============================

  /// Initialiser tous les services (optionnel)
  static Future<void> initialize() async {
    // Nettoyer le cache expiré au démarrage
    await CacheService.clearExpiredCache(const Duration(hours: 24));

    // Vérifier la connexion
    final hasConnection = await BaseApiService.checkConnection();
    if (!hasConnection) {
      print('Aucune connexion internet détectée');
    }
  }

  /// Récupérer toutes les données principales avec cache
  static Future<Map<String, dynamic>> getAllData() async {
    try {
      final futures = await Future.wait([
        DashboardService.getDashboardDataWithCache(),
        DataService.getAllMainData(),
        LessonsService.getTodayLessonsWithCache(),
      ]);

      final dashboard = futures[0];
      final mainData = futures[1];
      final todayLessons = futures[2];

      return {
        'success': true,
        'dashboard': dashboard?['data'],
        'batches': mainData['batches'],
        'sessions': mainData['sessions'],
        'trainings': mainData['trainings'],
        'today_lessons': todayLessons?['lessons'],
        'from_cache': {
          'dashboard': dashboard?['from_cache'] ?? false,
          'main_data': mainData['from_cache'],
          'today_lessons': todayLessons?['from_cache'] ?? false,
        }
      };
    } catch (e) {
      print('Erreur get all data: $e');
      return {
        'success': false,
        'message': 'Erreur lors de la récupération des données',
        'error': e.toString()
      };
    }
  }

  /// Rafraîchir toutes les données
  static Future<Map<String, dynamic>> refreshAllData() async {
    await CacheService.clearAllCache();
    return await getAllData();
  }

  /// Obtenir les informations sur l'état de l'application
  static Future<Map<String, dynamic>> getAppStatus() async {
    final isAuth = await isAuthenticated();
    final hasConnection = await BaseApiService.checkConnection();
    final cacheInfo = await CacheService.getCacheInfo();

    return {
      'authenticated': isAuth,
      'connected': hasConnection,
      'cache_info': cacheInfo,
    };
  }

  // ===============================
  // MÉTHODES DÉPRÉCIÉES (pour compatibilité)
  // ===============================

  /// @deprecated Utiliser BaseApiService.getHeaders()
  static Map<String, String> _getHeaders({bool includeAuth = true}) =>
      BaseApiService.getHeaders(includeAuth: includeAuth);

  /// @deprecated Utiliser BaseApiService.getAuthHeaders()
  static Future<Map<String, String>> _getAuthHeaders() =>
      BaseApiService.getAuthHeaders();

  /// @deprecated Utiliser BaseApiService.getToken()
  static Future<String?> _getToken() => BaseApiService.getToken();

  /// @deprecated Utiliser CacheService.saveToCache()
  static Future<void> saveToCache(String key, dynamic data) =>
      CacheService.saveToCache(key, data);

  /// @deprecated Utiliser CacheService.getFromCache()
  static Future<dynamic> getFromCache(String key) =>
      CacheService.getFromCache(key);

  /// @deprecated Utiliser CacheService.isCacheValid()
  static Future<bool> isCacheValid(Duration maxAge) =>
      CacheService.isCacheValid(maxAge);

  /// @deprecated Utiliser BaseApiService.getErrorMessage()
  static String getErrorMessage(int statusCode) =>
      BaseApiService.getErrorMessage(statusCode);

  /// @deprecated Utiliser BaseApiService.handleApiError()
  static Future<Map<String, dynamic>> handleApiError(dynamic response) async =>
      BaseApiService.handleApiError(response);
}