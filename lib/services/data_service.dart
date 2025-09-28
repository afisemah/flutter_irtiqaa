// services/data_service.dart
import 'dart:convert';
import 'base_api_service.dart';
import 'cache_service.dart';
import 'auth_service.dart';

/// Service pour la gestion des données (batches, sessions, formations)
class DataService {

  // ===============================
  // GROUPES (BATCHES)
  // ===============================

  /// Récupérer la liste des groupes
  static Future<Map<String, dynamic>> getBatches() async {
    try {
      final response = await BaseApiService.get('/batches');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'batches': data['batches'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des groupes'
      };
    } catch (e) {
      print('Erreur batches: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les groupes avec cache
  static Future<Map<String, dynamic>> getBatchesWithCache() async {
    // Cache de 15 minutes pour les groupes
    if (await CacheService.isCacheValid(const Duration(minutes: 15))) {
      final cachedData = await CacheService.getBatchesCache();
      if (cachedData != null) {
        return {
          'success': true,
          'batches': cachedData,
          'from_cache': true
        };
      }
    }

    final result = await getBatches();
    if (result['success'] == true) {
      await CacheService.saveBatchesCache(result['batches']);
    }
    return result;
  }

  // ===============================
  // SESSIONS
  // ===============================

  /// Récupérer la liste des sessions
  static Future<Map<String, dynamic>> getSessions() async {
    try {
      final response = await BaseApiService.get('/sessions');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'sessions': data['sessions'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des sessions'
      };
    } catch (e) {
      print('Erreur sessions: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les sessions avec cache
  static Future<Map<String, dynamic>> getSessionsWithCache() async {
    // Cache de 10 minutes pour les sessions
    if (await CacheService.isCacheValid(const Duration(minutes: 10))) {
      final cachedData = await CacheService.getSessionsCache();
      if (cachedData != null) {
        return {
          'success': true,
          'sessions': cachedData,
          'from_cache': true
        };
      }
    }

    final result = await getSessions();
    if (result['success'] == true) {
      await CacheService.saveSessionsCache(result['sessions']);
    }
    return result;
  }

  /// S'inscrire à une session
  static Future<Map<String, dynamic>> enrollInSession(String sessionId) async {
    try {
      final response = await BaseApiService.post('/sessions/$sessionId/enroll');

      if (response.statusCode == 200) {
        // Invalider le cache des sessions après inscription
        await CacheService.clearCacheKey('cached_sessions');

        return {
          'success': true,
          'message': 'Inscription réussie'
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur lors de l\'inscription à la session: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Se désinscrire d'une session
  static Future<Map<String, dynamic>> unenrollFromSession(String sessionId) async {
    try {
      final response = await BaseApiService.delete('/sessions/$sessionId/unenroll');

      if (response.statusCode == 200) {
        // Invalider le cache des sessions après désinscription
        await CacheService.clearCacheKey('cached_sessions');

        return {
          'success': true,
          'message': 'Désinscription réussie'
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur lors de la désinscription: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // FORMATIONS INDIVIDUELLES
  // ===============================

  /// Récupérer la liste des formations individuelles
  static Future<Map<String, dynamic>> getIndividualTrainings() async {
    try {
      final response = await BaseApiService.get('/individual-trainings');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'trainings': data['trainings'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des formations individuelles'
      };
    } catch (e) {
      print('Erreur individual trainings: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les formations individuelles avec cache
  static Future<Map<String, dynamic>> getIndividualTrainingsWithCache() async {
    // Cache de 20 minutes pour les formations
    if (await CacheService.isCacheValid(const Duration(minutes: 20))) {
      final cachedData = await CacheService.getTrainingsCache();
      if (cachedData != null) {
        return {
          'success': true,
          'trainings': cachedData,
          'from_cache': true
        };
      }
    }

    final result = await getIndividualTrainings();
    if (result['success'] == true) {
      await CacheService.saveTrainingsCache(result['trainings']);
    }
    return result;
  }

  /// S'inscrire à une formation individuelle
  static Future<Map<String, dynamic>> enrollInTraining(String trainingId) async {
    try {
      final response = await BaseApiService.post('/individual-trainings/$trainingId/enroll');

      if (response.statusCode == 200) {
        // Invalider le cache des formations après inscription
        await CacheService.clearCacheKey('cached_trainings');

        return {
          'success': true,
          'message': 'Inscription à la formation réussie'
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur lors de l\'inscription à la formation: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // RECHERCHE ET FILTRAGE
  // ===============================

  /// Rechercher dans les groupes
  static Future<Map<String, dynamic>> searchBatches(String query) async {
    try {
      final response = await BaseApiService.get('/batches/search?q=$query');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'batches': data['batches'] ?? data ?? []
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur search batches: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Rechercher dans les sessions
  static Future<Map<String, dynamic>> searchSessions(String query) async {
    try {
      final response = await BaseApiService.get('/sessions/search?q=$query');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'sessions': data['sessions'] ?? data ?? []
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur search sessions: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Filtrer les sessions par critères
  static Future<Map<String, dynamic>> filterSessions({
    String? category,
    String? level,
    String? instructor,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (category != null) queryParams['category'] = category;
      if (level != null) queryParams['level'] = level;
      if (instructor != null) queryParams['instructor'] = instructor;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final uri = Uri.parse('${BaseApiService.baseUrl}/sessions/filter')
          .replace(queryParameters: queryParams);

      final response = await BaseApiService.get(uri.path + '?' + uri.query);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'sessions': data['sessions'] ?? data ?? []
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur filter sessions: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // MÉTHODES UTILITAIRES
  // ===============================

  /// Récupérer toutes les données principales
  static Future<Map<String, dynamic>> getAllMainData() async {
    try {
      final futures = await Future.wait([
        getBatchesWithCache(),
        getSessionsWithCache(),
        getIndividualTrainingsWithCache(),
      ]);

      final batches = futures[0];
      final sessions = futures[1];
      final trainings = futures[2];

      return {
        'success': true,
        'batches': batches['success'] ? batches['batches'] : [],
        'sessions': sessions['success'] ? sessions['sessions'] : [],
        'trainings': trainings['success'] ? trainings['trainings'] : [],
        'from_cache': {
          'batches': batches['from_cache'] ?? false,
          'sessions': sessions['from_cache'] ?? false,
          'trainings': trainings['from_cache'] ?? false,
        }
      };
    } catch (e) {
      print('Erreur get all main data: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Rafraîchir toutes les données
  static Future<Map<String, dynamic>> refreshAllData() async {
    // Nettoyer le cache
    await CacheService.clearCacheKey('cached_batches');
    await CacheService.clearCacheKey('cached_sessions');
    await CacheService.clearCacheKey('cached_trainings');

    // Récupérer les nouvelles données
    return await getAllMainData();
  }

  // ===============================
  // MÉTHODES DE COMPATIBILITÉ
  // ===============================

  /// Méthode simplifiée pour l'inscription aux sessions
  static Future<bool> enrollInSessionSimple(String sessionId) async {
    final result = await enrollInSession(sessionId);
    return result['success'] == true;
  }

  /// Méthode simplifiée pour la désinscription des sessions
  static Future<bool> unenrollFromSessionSimple(String sessionId) async {
    final result = await unenrollFromSession(sessionId);
    return result['success'] == true;
  }
}