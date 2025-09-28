// services/cache_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service pour la gestion du cache local
class CacheService {

  // ===============================
  // CONSTANTES
  // ===============================

  static const String _lastCacheUpdateKey = 'last_cache_update';
  static const String _cachedDashboardKey = 'cached_dashboard';
  static const String _cachedBatchesKey = 'cached_batches';
  static const String _cachedSessionsKey = 'cached_sessions';
  static const String _cachedTrainingsKey = 'cached_trainings';
  static const String _cachedTodayLessonsKey = 'cached_today_lessons';

  // ===============================
  // GESTION DU CACHE
  // ===============================

  /// Sauvegarder des données en cache
  static Future<void> saveToCache(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(data));
      await prefs.setString(_lastCacheUpdateKey, DateTime.now().toIso8601String());
    } catch (e) {
      print('Erreur lors de la sauvegarde en cache ($key): $e');
    }
  }

  /// Récupérer des données depuis le cache
  static Future<dynamic> getFromCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(key);
      if (cachedData != null) {
        return jsonDecode(cachedData);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération du cache ($key): $e');
      return null;
    }
  }

  /// Vérifier si le cache est encore valide
  static Future<bool> isCacheValid(Duration maxAge) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastUpdateString = prefs.getString(_lastCacheUpdateKey);

      if (lastUpdateString == null) return false;

      final lastUpdate = DateTime.parse(lastUpdateString);
      final now = DateTime.now();

      return now.difference(lastUpdate) < maxAge;
    } catch (e) {
      print('Erreur lors de la vérification du cache: $e');
      return false;
    }
  }

  /// Vérifier si une clé spécifique existe en cache
  static Future<bool> hasCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(key);
    } catch (e) {
      print('Erreur lors de la vérification de l\'existence du cache ($key): $e');
      return false;
    }
  }

  // ===============================
  // NETTOYAGE DU CACHE
  // ===============================

  /// Nettoyer tout le cache
  static Future<void> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedDashboardKey);
      await prefs.remove(_cachedBatchesKey);
      await prefs.remove(_cachedSessionsKey);
      await prefs.remove(_cachedTrainingsKey);
      await prefs.remove(_cachedTodayLessonsKey);
      await prefs.remove(_lastCacheUpdateKey);
    } catch (e) {
      print('Erreur lors du nettoyage du cache: $e');
    }
  }

  /// Nettoyer une clé spécifique du cache
  static Future<void> clearCacheKey(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (e) {
      print('Erreur lors du nettoyage de la clé cache ($key): $e');
    }
  }

  /// Nettoyer le cache expiré
  static Future<void> clearExpiredCache(Duration maxAge) async {
    try {
      final isValid = await isCacheValid(maxAge);
      if (!isValid) {
        await clearAllCache();
      }
    } catch (e) {
      print('Erreur lors du nettoyage du cache expiré: $e');
    }
  }

  // ===============================
  // MÉTHODES SPÉCIALISÉES
  // ===============================

  /// Sauvegarder les données du dashboard
  static Future<void> saveDashboardCache(dynamic data) async {
    await saveToCache(_cachedDashboardKey, data);
  }

  /// Récupérer les données du dashboard depuis le cache
  static Future<dynamic> getDashboardCache() async {
    return await getFromCache(_cachedDashboardKey);
  }

  /// Sauvegarder les leçons d'aujourd'hui
  static Future<void> saveTodayLessonsCache(dynamic data) async {
    await saveToCache(_cachedTodayLessonsKey, data);
  }

  /// Récupérer les leçons d'aujourd'hui depuis le cache
  static Future<dynamic> getTodayLessonsCache() async {
    return await getFromCache(_cachedTodayLessonsKey);
  }

  /// Sauvegarder les groupes (batches)
  static Future<void> saveBatchesCache(dynamic data) async {
    await saveToCache(_cachedBatchesKey, data);
  }

  /// Récupérer les groupes depuis le cache
  static Future<dynamic> getBatchesCache() async {
    return await getFromCache(_cachedBatchesKey);
  }

  /// Sauvegarder les sessions
  static Future<void> saveSessionsCache(dynamic data) async {
    await saveToCache(_cachedSessionsKey, data);
  }

  /// Récupérer les sessions depuis le cache
  static Future<dynamic> getSessionsCache() async {
    return await getFromCache(_cachedSessionsKey);
  }

  /// Sauvegarder les formations individuelles
  static Future<void> saveTrainingsCache(dynamic data) async {
    await saveToCache(_cachedTrainingsKey, data);
  }

  /// Récupérer les formations individuelles depuis le cache
  static Future<dynamic> getTrainingsCache() async {
    return await getFromCache(_cachedTrainingsKey);
  }

  // ===============================
  // UTILITAIRES
  // ===============================

  /// Obtenir la taille approximative du cache
  static Future<int> getCacheSize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int size = 0;

      final keys = [
        _cachedDashboardKey,
        _cachedBatchesKey,
        _cachedSessionsKey,
        _cachedTrainingsKey,
        _cachedTodayLessonsKey,
      ];

      for (final key in keys) {
        final data = prefs.getString(key);
        if (data != null) {
          size += data.length;
        }
      }

      return size;
    } catch (e) {
      print('Erreur lors du calcul de la taille du cache: $e');
      return 0;
    }
  }

  /// Obtenir les informations sur le cache
  static Future<Map<String, dynamic>> getCacheInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastUpdateString = prefs.getString(_lastCacheUpdateKey);
      final size = await getCacheSize();

      return {
        'last_update': lastUpdateString,
        'size_bytes': size,
        'has_dashboard': await hasCache(_cachedDashboardKey),
        'has_batches': await hasCache(_cachedBatchesKey),
        'has_sessions': await hasCache(_cachedSessionsKey),
        'has_trainings': await hasCache(_cachedTrainingsKey),
        'has_today_lessons': await hasCache(_cachedTodayLessonsKey),
      };
    } catch (e) {
      print('Erreur lors de la récupération des infos cache: $e');
      return {};
    }
  }
}