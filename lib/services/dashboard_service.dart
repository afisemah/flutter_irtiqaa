// services/dashboard_service.dart
import 'dart:convert';
import 'base_api_service.dart';
import 'cache_service.dart';
import 'auth_service.dart';

/// Service pour la gestion du tableau de bord
class DashboardService {

  // ===============================
  // DONNÉES DU DASHBOARD
  // ===============================

  /// Récupérer les données du dashboard depuis l'API
  static Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await BaseApiService.get('/dashboard');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data
        };
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        return {
          'success': false,
          'message': 'Session expirée'
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération du dashboard'
      };
    } catch (e) {
      print('Erreur dashboard: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les données du dashboard avec cache
  static Future<Map<String, dynamic>> getDashboardDataWithCache() async {
    // Essayer le cache d'abord si valide (cache de 5 minutes)
    if (await CacheService.isCacheValid(const Duration(minutes: 5))) {
      final cachedData = await CacheService.getDashboardCache();
      if (cachedData != null) {
        return {
          'success': true,
          'data': cachedData,
          'from_cache': true
        };
      }
    }

    // Récupérer depuis l'API
    final result = await getDashboardData();
    if (result['success'] == true) {
      await CacheService.saveDashboardCache(result['data']);
    }
    return result;
  }

  /// Forcer le rechargement des données du dashboard
  static Future<Map<String, dynamic>> refreshDashboardData() async {
    // Nettoyer le cache du dashboard
    await CacheService.clearCacheKey('cached_dashboard');

    // Récupérer les nouvelles données
    final result = await getDashboardData();
    if (result['success'] == true) {
      await CacheService.saveDashboardCache(result['data']);
    }

    return result;
  }

  // ===============================
  // DONNÉES DE LA PAGE "AUJOURD'HUI"
  // ===============================

  /// Récupérer les données de la page "aujourd'hui"
  static Future<Map<String, dynamic>> getTodayPageData() async {
    try {
      final response = await BaseApiService.get('/today-page-data');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data
        };
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        return {
          'success': false,
          'message': 'Session expirée'
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des données d\'aujourd\'hui'
      };
    } catch (e) {
      print('Erreur today page data: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // STATISTIQUES ET MÉTRIQUES
  // ===============================

  /// Récupérer les statistiques de l'étudiant
  static Future<Map<String, dynamic>> getStudentStats() async {
    try {
      final response = await BaseApiService.get('/student/stats');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'stats': data
        };
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        return {
          'success': false,
          'message': 'Session expirée'
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des statistiques'
      };
    } catch (e) {
      print('Erreur student stats: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer le progrès de l'étudiant
  static Future<Map<String, dynamic>> getStudentProgress() async {
    try {
      final response = await BaseApiService.get('/student/progress');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'progress': data
        };
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        return {
          'success': false,
          'message': 'Session expirée'
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération du progrès'
      };
    } catch (e) {
      print('Erreur student progress: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // NOTIFICATIONS ET ALERTES
  // ===============================

  /// Récupérer les notifications de l'étudiant
  static Future<Map<String, dynamic>> getNotifications() async {
    try {
      final response = await BaseApiService.get('/notifications');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'notifications': data['notifications'] ?? data ?? []
        };
      } else if (response.statusCode == 401) {
        await AuthService.logout();
        return {
          'success': false,
          'message': 'Session expirée'
        };
      }

      return {
        'success': false,
        'message': 'Erreur lors de la récupération des notifications'
      };
    } catch (e) {
      print('Erreur notifications: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Marquer une notification comme lue
  static Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      final response = await BaseApiService.put('/notifications/$notificationId/read');
      return response.statusCode == 200;
    } catch (e) {
      print('Erreur lors du marquage de la notification: $e');
      return false;
    }
  }

  /// Marquer toutes les notifications comme lues
  static Future<bool> markAllNotificationsAsRead() async {
    try {
      final response = await BaseApiService.put('/notifications/read-all');
      return response.statusCode == 200;
    } catch (e) {
      print('Erreur lors du marquage de toutes les notifications: $e');
      return false;
    }
  }

  // ===============================
  // RÉSUMÉ DASHBOARD COMPLET
  // ===============================

  /// Récupérer toutes les données nécessaires pour le dashboard
  static Future<Map<String, dynamic>> getCompleteDashboard() async {
    try {
      // Récupérer toutes les données en parallèle
      final futures = await Future.wait([
        getDashboardDataWithCache(),
        getTodayPageData(),
        getNotifications(),
      ]);

      final dashboardData = futures[0];
      final todayData = futures[1];
      final notifications = futures[2];

      return {
        'success': true,
        'dashboard': dashboardData['success'] ? dashboardData['data'] : null,
        'today': todayData['success'] ? todayData['data'] : null,
        'notifications': notifications['success'] ? notifications['notifications'] : [],
        'from_cache': dashboardData['from_cache'] ?? false,
      };
    } catch (e) {
      print('Erreur complete dashboard: $e');
      return BaseApiService.handleException(e);
    }
  }
}