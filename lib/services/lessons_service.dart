// services/lessons_service.dart
import 'dart:convert';
import 'base_api_service.dart';
import 'cache_service.dart';
import 'auth_service.dart';

/// Service pour la gestion des leçons et cours
class LessonsService {

  // ===============================
  // LEÇONS D'AUJOURD'HUI
  // ===============================

  /// Récupérer les leçons d'aujourd'hui
  static Future<Map<String, dynamic>> getTodayLessons() async {
    try {
      final response = await BaseApiService.get('/lessons/today');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des cours d\'aujourd\'hui'
      };
    } catch (e) {
      print('Erreur today lessons: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les leçons d'aujourd'hui avec cache
  static Future<Map<String, dynamic>> getTodayLessonsWithCache() async {
    // Cache plus court pour les leçons (2 minutes)
    if (await CacheService.isCacheValid(const Duration(minutes: 2))) {
      final cachedData = await CacheService.getTodayLessonsCache();
      if (cachedData != null) {
        return {
          'success': true,
          'lessons': cachedData,
          'from_cache': true
        };
      }
    }

    final result = await getTodayLessons();
    if (result['success'] == true) {
      await CacheService.saveTodayLessonsCache(result['lessons']);
    }
    return result;
  }

  /// Récupérer le cours d'aujourd'hui (premier cours de la liste)
  static Future<Map<String, dynamic>?> getTodayCourse() async {
    final result = await getTodayLessons();
    if (result['success'] == true && result['lessons'] != null) {
      final lessons = result['lessons'] as List;
      if (lessons.isNotEmpty) {
        return lessons.first;
      }
    }
    return null;
  }

  // ===============================
  // LEÇONS PAR PÉRIODE
  // ===============================

  /// Récupérer les leçons de cette semaine
  static Future<Map<String, dynamic>> getWeekLessons() async {
    try {
      final response = await BaseApiService.get('/lessons/week');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des cours de la semaine'
      };
    } catch (e) {
      print('Erreur week lessons: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les leçons de ce mois
  static Future<Map<String, dynamic>> getMonthLessons() async {
    try {
      final response = await BaseApiService.get('/lessons/month');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des cours du mois'
      };
    } catch (e) {
      print('Erreur month lessons: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les leçons par plage de dates
  static Future<Map<String, dynamic>> getLessonsByDateRange(
      DateTime startDate,
      DateTime endDate
      ) async {
    try {
      final start = startDate.toIso8601String().split('T')[0];
      final end = endDate.toIso8601String().split('T')[0];

      final response = await BaseApiService.get('/lessons/range?start=$start&end=$end');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des cours'
      };
    } catch (e) {
      print('Erreur lessons by date range: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // DÉTAILS DES LEÇONS
  // ===============================

  /// Récupérer les détails d'une leçon
  static Future<Map<String, dynamic>> getLessonDetails(String lessonId) async {
    try {
      final response = await BaseApiService.get('/lessons/$lessonId');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lesson': data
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
        'message': 'Erreur lors de la récupération des détails de la leçon'
      };
    } catch (e) {
      print('Erreur lesson details: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les ressources d'une leçon
  static Future<Map<String, dynamic>> getLessonResources(String lessonId) async {
    try {
      final response = await BaseApiService.get('/lessons/$lessonId/resources');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'resources': data['resources'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des ressources'
      };
    } catch (e) {
      print('Erreur lesson resources: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // PRÉSENCE ET PARTICIPATION
  // ===============================

  /// Marquer la présence à une leçon
  static Future<Map<String, dynamic>> markAttendance(String lessonId) async {
    try {
      final response = await BaseApiService.post('/lessons/$lessonId/attendance');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Présence marquée avec succès'
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur mark attendance: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer l'historique de présence
  static Future<Map<String, dynamic>> getAttendanceHistory() async {
    try {
      final response = await BaseApiService.get('/student/attendance');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'attendance': data['attendance'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération de l\'historique de présence'
      };
    } catch (e) {
      print('Erreur attendance history: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // DEVOIRS ET ÉVALUATIONS
  // ===============================

  /// Récupérer les devoirs d'une leçon
  static Future<Map<String, dynamic>> getLessonHomework(String lessonId) async {
    try {
      final response = await BaseApiService.get('/lessons/$lessonId/homework');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'homework': data['homework'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des devoirs'
      };
    } catch (e) {
      print('Erreur lesson homework: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Soumettre un devoir
  static Future<Map<String, dynamic>> submitHomework(
      String homeworkId,
      Map<String, dynamic> submission
      ) async {
    try {
      final response = await BaseApiService.post(
          '/homework/$homeworkId/submit',
          body: submission
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Devoir soumis avec succès'
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur submit homework: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Récupérer les notes et évaluations
  static Future<Map<String, dynamic>> getGrades() async {
    try {
      final response = await BaseApiService.get('/student/grades');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'grades': data['grades'] ?? data ?? []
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
        'message': 'Erreur lors de la récupération des notes'
      };
    } catch (e) {
      print('Erreur grades: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // RECHERCHE ET FILTRAGE
  // ===============================

  /// Rechercher des leçons
  static Future<Map<String, dynamic>> searchLessons(String query) async {
    try {
      final response = await BaseApiService.get('/lessons/search?q=$query');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur search lessons: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Filtrer les leçons par matière
  static Future<Map<String, dynamic>> getLessonsBySubject(String subject) async {
    try {
      final response = await BaseApiService.get('/lessons/subject/$subject');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'lessons': data['lessons'] ?? data ?? []
        };
      } else {
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('Erreur lessons by subject: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // MÉTHODES UTILITAIRES
  // ===============================

  /// Vérifier si une leçon est en cours
  static bool isLessonOngoing(Map<String, dynamic> lesson) {
    try {
      final now = DateTime.now();
      final startTime = DateTime.parse(lesson['start_time']);
      final endTime = DateTime.parse(lesson['end_time']);

      return now.isAfter(startTime) && now.isBefore(endTime);
    } catch (e) {
      return false;
    }
  }

  /// Vérifier si une leçon est à venir
  static bool isLessonUpcoming(Map<String, dynamic> lesson) {
    try {
      final now = DateTime.now();
      final startTime = DateTime.parse(lesson['start_time']);

      return now.isBefore(startTime);
    } catch (e) {
      return false;
    }
  }

  /// Vérifier si une leçon est terminée
  static bool isLessonCompleted(Map<String, dynamic> lesson) {
    try {
      final now = DateTime.now();
      final endTime = DateTime.parse(lesson['end_time']);

      return now.isAfter(endTime);
    } catch (e) {
      return false;
    }
  }

  /// Obtenir la prochaine leçon
  static Future<Map<String, dynamic>?> getNextLesson() async {
    final result = await getTodayLessons();
    if (result['success'] == true) {
      final lessons = result['lessons'] as List;
      final now = DateTime.now();

      for (final lesson in lessons) {
        if (isLessonUpcoming(lesson)) {
          return lesson;
        }
      }
    }
    return null;
  }

  /// Rafraîchir les données des leçons
  static Future<Map<String, dynamic>> refreshTodayLessons() async {
    await CacheService.clearCacheKey('cached_today_lessons');
    return await getTodayLessons();
  }
}