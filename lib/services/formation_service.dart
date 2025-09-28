import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/formation_models.dart';

class FormationService {
  static const String _baseUrl = 'http://irtiqaa.infosmile17.com';
  static const Duration _timeout = Duration(seconds: 30);

  // Headers par défaut
  static const Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============================================
  // MÉTHODES UTILITAIRES AMÉLIORÉES
  // ============================================

  /// Récupérer le token d'authentification
  static Future<String?> _getAuthToken() async {
    print('🔐 [FormationService] Récupération du token...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        print('✅ [FormationService] Token trouvé: ${token.substring(0, 10)}...');
      } else {
        print('⚠️ [FormationService] Aucun token trouvé');
      }

      return token;
    } catch (e) {
      print('❌ [FormationService] Erreur token: $e');
      return null;
    }
  }

  /// Créer les headers avec authentification
  static Future<Map<String, String>> _getHeaders() async {
    final headers = Map<String, String>.from(_defaultHeaders);
    final token = await _getAuthToken();

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// ✅ NOUVEAU: Validation sécurisée des données JSON
  static T? _safeJsonParse<T>(
      dynamic data,
      String key,
      T Function(dynamic) parser, {
        T? defaultValue,
      }) {
    try {
      if (data == null || data[key] == null) {
        return defaultValue;
      }
      return parser(data[key]);
    } catch (e) {
      print('❌ [FormationService] Erreur parsing $key: $e');
      return defaultValue;
    }
  }

  /// ✅ NOUVEAU: Conversion sécurisée des listes
  static List<T> _safeListConvert<T>(
      dynamic data,
      String key,
      T Function(Map<String, dynamic>) fromJson
      ) {
    try {
      if (data == null || data[key] == null) {
        return <T>[];
      }

      final listData = data[key];
      if (listData is! List) {
        print('⚠️ [FormationService] $key n\'est pas une liste: ${listData.runtimeType}');
        return <T>[];
      }

      return listData
          .where((item) => item != null)
          .cast<Map<String, dynamic>>()
          .map((json) => fromJson(json))
          .toList();

    } catch (e) {
      print('❌ [FormationService] Erreur conversion liste $key: $e');
      return <T>[];
    }
  }

  /// ✅ AMÉLIORÉ: Gestion d'erreurs plus robuste
  static String _handleError(int statusCode, Map<String, dynamic>? body) {
    String errorMessage;

    // Messages d'erreur en arabe et français
    switch (statusCode) {
      case 401:
        errorMessage = 'غير مصرح بالوصول / Non autorisé';
        break;
      case 403:
        errorMessage = 'ممنوع الوصول / Accès interdit';
        break;
      case 404:
        errorMessage = 'المورد غير موجود / Ressource introuvable';
        break;
      case 422:
        errorMessage = body?['message'] ?? 'بيانات غير صحيحة / Données invalides';
        break;
      case 500:
        errorMessage = 'خطأ في الخادم / Erreur serveur';
        break;
      default:
        errorMessage = body?['message'] ?? 'خطأ غير متوقع / Erreur inattendue';
        break;
    }

    print('❌ [FormationService] Erreur $statusCode: $errorMessage');
    return errorMessage;
  }

  /// ✅ AMÉLIORÉ: Requête HTTP avec meilleure gestion des erreurs
  static Future<ApiResponse<T>> _makeRequest<T>(
      String endpoint,
      String method, {
        Map<String, dynamic>? body,
        T Function(dynamic)? fromJson,
      }) async {

    final startTime = DateTime.now();
    print('\n🚀 [FormationService] $method $_baseUrl$endpoint');

    if (body != null) {
      print('📦 [FormationService] Body: ${jsonEncode(body)}');
    }

    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$_baseUrl$endpoint');

      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          response = await http.post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(_timeout);
          break;
        default:
          throw Exception('Méthode HTTP non supportée: $method');
      }

      final duration = DateTime.now().difference(startTime);
      print('⏱️ [FormationService] ${duration.inMilliseconds}ms - Status: ${response.statusCode}');

      // ✅ AMÉLIORATION: Afficher la réponse complète pour debug
      print('📄 [FormationService] RÉPONSE COMPLÈTE:');
      print('=' * 50);
      print(response.body);
      print('=' * 50);

      // ✅ Vérification du format JSON
      if (!_isValidJsonFormat(response.body)) {
        print('❌ [FormationService] Format non-JSON détecté');
        return ApiResponse<T>(
          success: false,
          message: 'Réponse non-JSON du serveur',
          error: {'response_body': response.body},
        );
      }

      Map<String, dynamic> responseBody;
      try {
        responseBody = jsonDecode(response.body);
        print('✅ [FormationService] JSON décodé avec succès');

        // ✅ NOUVEAU: Afficher la structure de la réponse
        print('📊 [FormationService] Structure: ${responseBody.keys.toList()}');
        if (responseBody.containsKey('data')) {
          print('📊 [FormationService] Data type: ${responseBody['data']?.runtimeType}');
          if (responseBody['data'] is Map) {
            print('📊 [FormationService] Data keys: ${(responseBody['data'] as Map).keys.toList()}');
          }
        }

      } catch (e) {
        print('❌ [FormationService] Erreur décodage JSON: $e');
        return ApiResponse<T>(
          success: false,
          message: 'JSON invalide',
          error: {'details': e.toString(), 'response_body': response.body},
        );
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final result = ApiResponse<T>(
            success: responseBody['success'] ?? true,
            data: fromJson != null ? fromJson(responseBody['data']) : responseBody['data'],
            message: responseBody['message'],
            errors: responseBody['errors'] != null ?
            List<String>.from(responseBody['errors']) : null,
          );

          print('✅ [FormationService] ApiResponse créé - Success: ${result.success}');
          if (result.message != null) {
            print('💬 [FormationService] Message: ${result.message}');
          }

          return result;
        } catch (e) {
          print('❌ [FormationService] Erreur création ApiResponse: $e');
          print('📊 [FormationService] Data problématique: ${responseBody['data']}');

          // ✅ NOUVEAU: Retourner les données brutes en cas d'erreur de parsing
          return ApiResponse<T>(
            success: false,
            message: 'Erreur de parsing des données',
            error: {
              'parsing_error': e.toString(),
              'raw_data': responseBody['data'],
            },
          );
        }
      } else {
        final errorMessage = _handleError(response.statusCode, responseBody);
        return ApiResponse<T>(
          success: false,
          message: errorMessage,
          error: {'code': response.statusCode},
          errors: responseBody['errors'] != null ?
          List<String>.from(responseBody['errors']) : null,
        );
      }

    } on SocketException catch (e) {
      print('🌐 [FormationService] Erreur réseau: $e');
      return ApiResponse<T>(
        success: false,
        message: 'لا يوجد اتصال بالإنترنت / Pas de connexion',
        error: {'type': 'network', 'details': e.toString()},
      );
    } on http.ClientException catch (e) {
      print('🖥️ [FormationService] Erreur client: $e');
      return ApiResponse<T>(
        success: false,
        message: 'فشل في الاتصال بالخادم / Erreur de connexion',
        error: {'type': 'client', 'details': e.toString()},
      );
    } catch (e) {
      print('💥 [FormationService] Erreur inattendue: $e');
      print('💥 [FormationService] Type: ${e.runtimeType}');
      return ApiResponse<T>(
        success: false,
        message: 'خطأ غير متوقع / Erreur inattendue: ${e.toString()}',
        error: {'type': 'unexpected', 'details': e.toString()},
      );
    }
  }

  /// ✅ NOUVEAU: Validation du format JSON
  static bool _isValidJsonFormat(String responseBody) {
    if (responseBody.isEmpty) return false;

    final trimmed = responseBody.trim();
    return (trimmed.startsWith('{') && trimmed.endsWith('}')) ||
        (trimmed.startsWith('[') && trimmed.endsWith(']'));
  }

  // ============================================
  // API BATCHES CORRIGÉE
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getBatches() async {
    print('📚 [FormationService] Chargement des batches...');

    final response = await _makeRequest<Map<String, dynamic>>(
      '/api/batches',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation batches...');

        try {
          // ✅ Conversion sécurisée avec gestion d'erreurs
          final result = <String, dynamic>{
            'registered_batches': _safeListConvert<BatchFormation>(
                data, 'registered_batches', (json) => BatchFormation.fromJson(json)
            ),
            'available_batches': _safeListConvert<BatchFormation>(
                data, 'available_batches', (json) => BatchFormation.fromJson(json)
            ),
            'is_logged_in': _safeJsonParse<bool>(data, 'is_logged_in', (v) => v as bool, defaultValue: false),
            'total_available': _safeJsonParse<int>(data, 'total_available', (v) => v as int, defaultValue: 0),
            'total_registered': _safeJsonParse<int>(data, 'total_registered', (v) => v as int, defaultValue: 0),
          };

          print('✅ [FormationService] Batches: ${result['available_batches'].length} disponibles, ${result['registered_batches'].length} inscrits');
          return result;

        } catch (e) {
          print('❌ [FormationService] Erreur transformation batches: $e');
          rethrow;
        }
      },
    );

    return response;
  }

  // ============================================
  // API PROGRAMMES CORRIGÉE
  // ============================================

  static Future<ApiResponse<List<FormationProgram>>> getPrograms() async {
    print('📋 [FormationService] Chargement programmes...');

    return await _makeRequest<List<FormationProgram>>(
      '/api/programs',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation programmes...');
        print('📊 [FormationService] Data reçue: $data');
        print('📊 [FormationService] Type de data: ${data.runtimeType}');

        try {
          List<FormationProgram> programs;

          // ✅ CORRECTION: Gérer les différents formats de réponse
          if (data is Map && data.containsKey('programs')) {
            // Format: {"programs": [...]}
            programs = _safeListConvert<FormationProgram>(
                data, 'programs', (json) => FormationProgram.fromJson(json)
            );
          } else if (data is List) {
            // Format: [...]
            programs = data
                .where((item) => item != null)
                .cast<Map<String, dynamic>>()
                .map((json) => FormationProgram.fromJson(json))
                .toList();
          } else {
            print('⚠️ [FormationService] Format de données inattendu pour programmes');
            programs = <FormationProgram>[];
          }

          print('✅ [FormationService] ${programs.length} programmes transformés');
          return programs;

        } catch (e) {
          print('❌ [FormationService] Erreur transformation programmes: $e');
          rethrow;
        }
      },
    );
  }

  // ============================================
  // API SESSIONS CORRIGÉE
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getSessions() async {
    print('🎯 [FormationService] Chargement sessions...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/sessions',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation sessions...');

        try {
          final result = <String, dynamic>{
            'registered_sessions': _safeListConvert<SessionFormation>(
                data, 'registered_sessions', (json) => SessionFormation.fromJson(json)
            ),
            'available_sessions': _safeListConvert<SessionFormation>(
                data, 'available_sessions', (json) => SessionFormation.fromJson(json)
            ),
            'is_logged_in': _safeJsonParse<bool>(data, 'is_logged_in', (v) => v as bool, defaultValue: false),
            'total_available': _safeJsonParse<int>(data, 'total_available', (v) => v as int, defaultValue: 0),
            'total_registered': _safeJsonParse<int>(data, 'total_registered', (v) => v as int, defaultValue: 0),
          };

          print('✅ [FormationService] Sessions: ${result['available_sessions'].length} disponibles');
          return result;

        } catch (e) {
          print('❌ [FormationService] Erreur transformation sessions: $e');
          rethrow;
        }
      },
    );
  }

  // ============================================
  // API FORMATIONS INDIVIDUELLES CORRIGÉE
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getIndividualTrainings() async {
    print('👤 [FormationService] Chargement formations individuelles...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/individual-trainings',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation formations individuelles...');

        try {
          final result = <String, dynamic>{
            'registered_individuals': _safeListConvert<IndividualTraining>(
                data, 'registered_individuals', (json) => IndividualTraining.fromJson(json)
            ),
            'available_individuals': _safeListConvert<IndividualTraining>(
                data, 'available_individuals', (json) => IndividualTraining.fromJson(json)
            ),
            'is_logged_in': _safeJsonParse<bool>(data, 'is_logged_in', (v) => v as bool, defaultValue: false),
            'total_available': _safeJsonParse<int>(data, 'total_available', (v) => v as int, defaultValue: 0),
            'total_registered': _safeJsonParse<int>(data, 'total_registered', (v) => v as int, defaultValue: 0),
          };

          print('✅ [FormationService] Formations individuelles: ${result['available_individuals'].length} disponibles');
          return result;

        } catch (e) {
          print('❌ [FormationService] Erreur transformation formations individuelles: $e');
          rethrow;
        }
      },
    );
  }

  // ============================================
  // ✅ NOUVEAU: MÉTHODE DE TEST POUR DEBUG
  // ============================================

  static Future<void> testAllEndpoints() async {
    print('\n🧪 [FormationService] DÉBUT DES TESTS...\n');

    // Test programmes
    print('🧪 Test 1: Programmes');
    final programsResponse = await getPrograms();
    print('Résultat programmes: ${programsResponse.success}');
    if (programsResponse.success && programsResponse.data != null) {
      print('Nombre de programmes: ${programsResponse.data!.length}');
    }

    // Test batches
    print('\n🧪 Test 2: Batches');
    final batchesResponse = await getBatches();
    print('Résultat batches: ${batchesResponse.success}');
    if (batchesResponse.success && batchesResponse.data != null) {
      final data = batchesResponse.data!;
      print('Batches disponibles: ${data['available_batches']?.length ?? 0}');
    }

    // Test sessions
    print('\n🧪 Test 3: Sessions');
    final sessionsResponse = await getSessions();
    print('Résultat sessions: ${sessionsResponse.success}');

    // Test formations individuelles
    print('\n🧪 Test 4: Formations individuelles');
    final individualResponse = await getIndividualTrainings();
    print('Résultat formations individuelles: ${individualResponse.success}');

    print('\n🧪 [FormationService] FIN DES TESTS\n');
  }

  // ============================================
  // API BATCH DETAILS & REGISTRATION
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getBatchDetails(int batchId) async {
    print('🔍 [FormationService] Chargement détails batch $batchId...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/batches/$batchId',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation détails batch...');
        try {
          return {
            'batch': BatchFormation.fromJson(data['batch']),
            'registration_info': data['registration_info'],
            'user_info': data['user_info'],
          };
        } catch (e) {
          print('❌ [FormationService] Erreur transformation détails batch: $e');
          rethrow;
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> registerToBatch(
      int batchId, RegistrationRequest request) async {
    print('📝 [FormationService] Inscription batch $batchId...');
    print('👤 [FormationService] Données: ${request.toJson()}');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/batches/$batchId/register',
      'POST',
      body: request.toJson(),
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // API SESSION DETAILS & REGISTRATION
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getSessionDetails(int sessionId) async {
    print('🔍 [FormationService] Chargement détails session $sessionId...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/sessions/$sessionId',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation détails session...');
        try {
          return {
            'session': SessionFormation.fromJson(data['session']),
            'registration_info': data['registration_info'],
            'user_info': data['user_info'],
          };
        } catch (e) {
          print('❌ [FormationService] Erreur transformation détails session: $e');
          rethrow;
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> registerToSession(
      int sessionId, RegistrationRequest request) async {
    print('📝 [FormationService] Inscription session $sessionId...');
    print('👤 [FormationService] Données: ${request.toJson()}');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/sessions/$sessionId/register',
      'POST',
      body: request.toJson(),
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // API INDIVIDUAL TRAINING DETAILS & REGISTRATION
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getIndividualTrainingDetails(int individualId) async {
    print('🔍 [FormationService] Chargement détails formation individuelle $individualId...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/individual-trainings/$individualId',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation détails formation individuelle...');
        try {
          return {
            'individual': IndividualTraining.fromJson(data['individual']),
            'registration_info': data['registration_info'],
            'user_info': data['user_info'],
          };
        } catch (e) {
          print('❌ [FormationService] Erreur transformation détails formation individuelle: $e');
          rethrow;
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> registerToIndividualTraining(
      int individualId, RegistrationRequest request) async {
    print('📝 [FormationService] Inscription formation individuelle $individualId...');
    print('👤 [FormationService] Données: ${request.toJson()}');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/individual-trainings/$individualId/register',
      'POST',
      body: request.toJson(),
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // API RECHERCHE GLOBALE
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> searchAllFormations(String query) async {
    print('🔍 [FormationService] Recherche globale: "$query"...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/search/formations?q=${Uri.encodeComponent(query)}',
      'GET',
      fromJson: (data) {
        print('🔄 [FormationService] Transformation résultats recherche...');
        try {
          final result = {
            'batches': _safeListConvert<BatchFormation>(
                data, 'batches', (json) => BatchFormation.fromJson(json)
            ),
            'sessions': _safeListConvert<SessionFormation>(
                data, 'sessions', (json) => SessionFormation.fromJson(json)
            ),
            'individuals': _safeListConvert<IndividualTraining>(
                data, 'individuals', (json) => IndividualTraining.fromJson(json)
            ),
            'total_found': _safeJsonParse<int>(data, 'total_found', (v) => v as int, defaultValue: 0),
          };

          print('✅ [FormationService] Résultats: ${result['total_found']} formations trouvées');
          return result;
        } catch (e) {
          print('❌ [FormationService] Erreur transformation recherche: $e');
          rethrow;
        }
      },
    );
  }

  // ============================================
  // MÉTHODES DE RECHERCHE SPÉCIFIQUES
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> checkBatchAvailability(int batchId) async {
    print('✅ [FormationService] Vérification disponibilité batch $batchId...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/batches/$batchId/check-availability',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<List<BatchFormation>>> searchBatches(String query) async {
    print('🔍 [FormationService] Recherche batches: "$query"...');

    return await _makeRequest<List<BatchFormation>>(
      '/api/batches/search?q=${Uri.encodeComponent(query)}',
      'GET',
      fromJson: (data) {
        try {
          return _safeListConvert<BatchFormation>(
              data, 'results', (json) => BatchFormation.fromJson(json)
          );
        } catch (e) {
          print('❌ [FormationService] Erreur recherche batches: $e');
          return <BatchFormation>[];
        }
      },
    );
  }

  static Future<ApiResponse<List<SessionFormation>>> searchSessions(String query) async {
    print('🔍 [FormationService] Recherche sessions: "$query"...');

    return await _makeRequest<List<SessionFormation>>(
      '/api/sessions/search?q=${Uri.encodeComponent(query)}',
      'GET',
      fromJson: (data) {
        try {
          return _safeListConvert<SessionFormation>(
              data, 'results', (json) => SessionFormation.fromJson(json)
          );
        } catch (e) {
          print('❌ [FormationService] Erreur recherche sessions: $e');
          return <SessionFormation>[];
        }
      },
    );
  }

  static Future<ApiResponse<List<IndividualTraining>>> searchIndividualTrainings(String query) async {
    print('🔍 [FormationService] Recherche formations individuelles: "$query"...');

    return await _makeRequest<List<IndividualTraining>>(
      '/api/individual-trainings/search?q=${Uri.encodeComponent(query)}',
      'GET',
      fromJson: (data) {
        try {
          return _safeListConvert<IndividualTraining>(
              data, 'results', (json) => IndividualTraining.fromJson(json)
          );
        } catch (e) {
          print('❌ [FormationService] Erreur recherche formations individuelles: $e');
          return <IndividualTraining>[];
        }
      },
    );
  }

  // ============================================
  // MÉTHODES DE GESTION DES INSCRIPTIONS
  // ============================================

  static Future<ApiResponse<List<Map<String, dynamic>>>> getMyRegistrations() async {
    print('👤 [FormationService] Chargement mes inscriptions...');

    return await _makeRequest<List<Map<String, dynamic>>>(
      '/api/my-registrations',
      'GET',
      fromJson: (data) {
        try {
          if (data is List) {
            return data.cast<Map<String, dynamic>>();
          } else if (data is Map && data.containsKey('registrations')) {
            return (data['registrations'] as List).cast<Map<String, dynamic>>();
          }
          return <Map<String, dynamic>>[];
        } catch (e) {
          print('❌ [FormationService] Erreur chargement inscriptions: $e');
          return <Map<String, dynamic>>[];
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> cancelRegistration(
      String type, int id) async {
    print('❌ [FormationService] Annulation inscription $type #$id...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/registrations/cancel',
      'POST',
      body: {'type': type, 'id': id},
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> updateRegistration(
      String type, int id, Map<String, dynamic> updates) async {
    print('✏️ [FormationService] Mise à jour inscription $type #$id...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/registrations/update',
      'POST',
      body: {'type': type, 'id': id, 'updates': updates},
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // MÉTHODES D'ÉVALUATION ET FEEDBACK
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> submitFeedback(
      String type, int id, Map<String, dynamic> feedback) async {
    print('📝 [FormationService] Soumission feedback $type #$id...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/feedback',
      'POST',
      body: {'type': type, 'id': id, 'feedback': feedback},
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getFeedback(
      String type, int id) async {
    print('📋 [FormationService] Chargement feedback $type #$id...');

    return await _makeRequest<List<Map<String, dynamic>>>(
      '/api/feedback/$type/$id',
      'GET',
      fromJson: (data) {
        try {
          if (data is List) {
            return data.cast<Map<String, dynamic>>();
          } else if (data is Map && data.containsKey('feedback')) {
            return (data['feedback'] as List).cast<Map<String, dynamic>>();
          }
          return <Map<String, dynamic>>[];
        } catch (e) {
          print('❌ [FormationService] Erreur chargement feedback: $e');
          return <Map<String, dynamic>>[];
        }
      },
    );
  }

  // ============================================
  // MÉTHODES DE NOTIFICATION
  // ============================================

  static Future<ApiResponse<List<Map<String, dynamic>>>> getNotifications() async {
    print('🔔 [FormationService] Chargement notifications...');

    return await _makeRequest<List<Map<String, dynamic>>>(
      '/api/notifications',
      'GET',
      fromJson: (data) {
        try {
          if (data is List) {
            return data.cast<Map<String, dynamic>>();
          } else if (data is Map && data.containsKey('notifications')) {
            return (data['notifications'] as List).cast<Map<String, dynamic>>();
          }
          return <Map<String, dynamic>>[];
        } catch (e) {
          print('❌ [FormationService] Erreur chargement notifications: $e');
          return <Map<String, dynamic>>[];
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> markNotificationRead(int notificationId) async {
    print('✅ [FormationService] Marquage notification $notificationId comme lue...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/notifications/$notificationId/read',
      'POST',
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> markAllNotificationsRead() async {
    print('✅ [FormationService] Marquage toutes notifications comme lues...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/notifications/mark-all-read',
      'POST',
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // MÉTHODES DE STATISTIQUES ET ANALYTICS
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getUserStats() async {
    print('📊 [FormationService] Chargement statistiques utilisateur...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/user/stats',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> getFormationStats(
      String type, int id) async {
    print('📊 [FormationService] Chargement statistiques $type #$id...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/stats/$type/$id',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // MÉTHODES DE CALENDRIER ET PLANNING
  // ============================================

  static Future<ApiResponse<List<Map<String, dynamic>>>> getCalendar(
      {DateTime? startDate, DateTime? endDate}) async {
    print('📅 [FormationService] Chargement calendrier...');

    String endpoint = '/api/calendar';
    if (startDate != null || endDate != null) {
      final params = <String, String>{};
      if (startDate != null) {
        params['start'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        params['end'] = endDate.toIso8601String().split('T')[0];
      }
      endpoint += '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    }

    return await _makeRequest<List<Map<String, dynamic>>>(
      endpoint,
      'GET',
      fromJson: (data) {
        try {
          if (data is List) {
            return data.cast<Map<String, dynamic>>();
          } else if (data is Map && data.containsKey('events')) {
            return (data['events'] as List).cast<Map<String, dynamic>>();
          }
          return <Map<String, dynamic>>[];
        } catch (e) {
          print('❌ [FormationService] Erreur chargement calendrier: $e');
          return <Map<String, dynamic>>[];
        }
      },
    );
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getTodayEvents() async {
    print('📅 [FormationService] Chargement événements du jour...');
    final today = DateTime.now();
    return await getCalendar(startDate: today, endDate: today);
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getUpcomingEvents(int days) async {
    print('📅 [FormationService] Chargement événements à venir ($days jours)...');
    final now = DateTime.now();
    final future = now.add(Duration(days: days));
    return await getCalendar(startDate: now, endDate: future);
  }

  // ============================================
  // MÉTHODES DE CERTIFICATS ET DIPLÔMES
  // ============================================

  static Future<ApiResponse<List<Map<String, dynamic>>>> getCertificates() async {
    print('🏆 [FormationService] Chargement certificats...');

    return await _makeRequest<List<Map<String, dynamic>>>(
      '/api/certificates',
      'GET',
      fromJson: (data) {
        try {
          if (data is List) {
            return data.cast<Map<String, dynamic>>();
          } else if (data is Map && data.containsKey('certificates')) {
            return (data['certificates'] as List).cast<Map<String, dynamic>>();
          }
          return <Map<String, dynamic>>[];
        } catch (e) {
          print('❌ [FormationService] Erreur chargement certificats: $e');
          return <Map<String, dynamic>>[];
        }
      },
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> downloadCertificate(int certificateId) async {
    print('💾 [FormationService] Téléchargement certificat #$certificateId...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/certificates/$certificateId/download',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // MÉTHODES DE CONFIGURATION ET PRÉFÉRENCES
  // ============================================

  static Future<ApiResponse<Map<String, dynamic>>> getUserPreferences() async {
    print('⚙️ [FormationService] Chargement préférences utilisateur...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/user/preferences',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> updateUserPreferences(
      Map<String, dynamic> preferences) async {
    print('⚙️ [FormationService] Mise à jour préférences utilisateur...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/user/preferences',
      'POST',
      body: preferences,
      fromJson: (data) => data ?? {},
    );
  }

  static Future<ApiResponse<Map<String, dynamic>>> getAppConfig() async {
    print('⚙️ [FormationService] Chargement configuration application...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/app-config',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // UTILITAIRES ET SANTÉ
  // ============================================

  static Future<bool> checkApiHealth() async {
    print('🏥 [FormationService] Vérification santé API...');
    try {
      final response = await _makeRequest<Map<String, dynamic>>(
          '/api/health-check', 'GET'
      );
      final isHealthy = response.success;
      print(isHealthy ? '✅ [FormationService] API en bonne santé' :
      '❌ [FormationService] API non disponible');
      return isHealthy;
    } catch (e) {
      print('❌ [FormationService] Erreur vérification API: $e');
      return false;
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getApiVersion() async {
    print('ℹ️ [FormationService] Récupération version API...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/version',
      'GET',
      fromJson: (data) => data ?? {},
    );
  }

  // ============================================
  // MÉTHODES DE CACHE ET SYNCHRONISATION
  // ============================================

  static Future<void> clearCache() async {
    print('🗑️ [FormationService] Nettoyage cache...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('formation_cache_'));
      for (final key in keys) {
        await prefs.remove(key);
      }
      print('✅ [FormationService] Cache nettoyé');
    } catch (e) {
      print('❌ [FormationService] Erreur nettoyage cache: $e');
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> syncData() async {
    print('🔄 [FormationService] Synchronisation données...');

    return await _makeRequest<Map<String, dynamic>>(
      '/api/sync',
      'POST',
      fromJson: (data) => data ?? {},
    );
  }

}