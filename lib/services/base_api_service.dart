// services/base_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Service de base pour toutes les requêtes API avec debug HTTP complet
class BaseApiService {
  static const String baseUrl = 'http://irtiqaa.infosmile17.com/api';

  // ===============================
  // 🔍 SYSTÈME DE DEBUG HTTP COMPLET
  // ===============================

  /// Logger pour les requêtes HTTP
  static void _logRequest(String method, String url, {
    Map<String, String>? headers,
    dynamic body,
  }) {
    print('\n🚀 ===== [HTTP REQUEST] =====');
    print('📍 Method: $method');
    print('🌐 URL: $url');
    print('📅 Time: ${DateTime.now().toIso8601String()}');

    if (headers != null && headers.isNotEmpty) {
      print('📋 Headers:');
      headers.forEach((key, value) {
        // Masquer les tokens sensibles
        if (key.toLowerCase().contains('authorization')) {
          print('   $key: ${value.length > 20 ? '${value.substring(0, 20)}...' : value}');
        } else {
          print('   $key: $value');
        }
      });
    }

    if (body != null) {
      print('📦 Request Body:');
      if (body is String) {
        try {
          final decodedBody = jsonDecode(body);
          print(JsonEncoder.withIndent('  ').convert(decodedBody));
        } catch (e) {
          print(body);
        }
      } else {
        print(JsonEncoder.withIndent('  ').convert(body));
      }
    } else {
      print('📦 Request Body: (vide)');
    }

    print('==============================\n');
  }

  /// Logger pour les réponses HTTP
  static void _logResponse(http.Response response, {String? requestMethod}) {
    print('\n📨 ===== [HTTP RESPONSE] =====');
    print('📍 Method: ${requestMethod ?? 'UNKNOWN'}');
    print('🌐 URL: ${response.request?.url ?? 'UNKNOWN'}');
    print('📅 Time: ${DateTime.now().toIso8601String()}');
    print('🎯 Status Code: ${response.statusCode}');
    print('📏 Content Length: ${response.body.length} bytes');

    // Headers de réponse
    if (response.headers.isNotEmpty) {
      print('📋 Response Headers:');
      response.headers.forEach((key, value) {
        print('   $key: $value');
      });
    }

    // Body de réponse avec formatting JSON
    print('📦 Response Body:');
    if (response.body.isNotEmpty) {
      try {
        final decodedBody = jsonDecode(response.body);
        final prettyJson = JsonEncoder.withIndent('  ').convert(decodedBody);
        print(prettyJson);

        // Analyse spéciale pour les données d'authentification
        _analyzeAuthResponse(decodedBody);

      } catch (e) {
        print(response.body);
        print('⚠️  Note: Response n\'est pas du JSON valide - Erreur: $e');
      }
    } else {
      print('(Response Body vide)');
    }

    print('==============================\n');
  }

  /// Analyse spécifique des réponses d'authentification
  static void _analyzeAuthResponse(dynamic data) {
    print('\n🔍 ===== [ANALYSE AUTH RESPONSE] =====');

    if (data is Map<String, dynamic>) {
      print('📋 Structure de la réponse (clés de premier niveau):');
      data.forEach((key, value) {
        print('   $key: ${value?.runtimeType ?? 'null'}');
      });

      // Analyse du token
      if (data.containsKey('token')) {
        final token = data['token'];
        print('\n🔐 === ANALYSE TOKEN ===');
        print('Token présent: ${token != null}');
        if (token != null) {
          print('Token type: ${token.runtimeType}');
          print('Token length: ${token.toString().length}');
          print('Token preview: ${token.toString().length > 30 ? '${token.toString().substring(0, 30)}...' : token}');
        }
      } else {
        print('\n❌ Aucun token trouvé dans la réponse');
      }

      // Analyse des données 'student' d'abord, puis 'user' comme fallback
      bool foundUserData = false;

      if (data.containsKey('student')) {
        final student = data['student'];
        print('\n👤 === ANALYSE STUDENT DATA ===');
        print('Student data présent: ${student != null}');
        foundUserData = true;

        if (student != null && student is Map<String, dynamic>) {
          print('Student data type: ${student.runtimeType}');
          print('Champs dans student:');
          student.forEach((key, value) {
            print('   $key: $value (${value?.runtimeType ?? 'null'})');
          });

          // Focus spécial sur l'ID
          if (student.containsKey('id')) {
            final studentId = student['id'];
            print('\n🎯 === ANALYSE STUDENT ID ===');
            print('Student ID trouvé: OUI');
            print('Student ID valeur: $studentId');
            print('Student ID type: ${studentId?.runtimeType ?? 'null'}');
            print('Student ID est null: ${studentId == null}');

            if (studentId != null) {
              if (studentId is String) {
                print('Student ID est String vide: ${studentId.isEmpty}');
                final parsed = int.tryParse(studentId);
                print('Student ID peut être converti en int: ${parsed != null}');
                if (parsed != null) {
                  print('Student ID converti: $parsed');
                  print('Student ID > 0: ${parsed > 0}');
                }
              } else if (studentId is int) {
                print('Student ID > 0: ${studentId > 0}');
              } else if (studentId is double) {
                print('Student ID > 0: ${studentId > 0}');
                print('Student ID comme int: ${studentId.toInt()}');
              }
            }
          } else {
            print('\n❌ Pas de champ "id" dans student data');
            print('Champs disponibles dans student: ${student.keys.toList()}');
          }
        } else if (student != null) {
          print('Student data n\'est pas un Map, type: ${student.runtimeType}');
          print('Student data contenu: $student');
        }
      }

      // Fallback vers 'user' si 'student' n'existe pas
      if (!foundUserData && data.containsKey('user')) {
        final user = data['user'];
        print('\n👤 === ANALYSE USER DATA (FALLBACK) ===');
        print('User data présent: ${user != null}');

        if (user != null && user is Map<String, dynamic>) {
          print('User data type: ${user.runtimeType}');
          print('Champs dans user:');
          user.forEach((key, value) {
            print('   $key: $value (${value?.runtimeType ?? 'null'})');
          });

          // Focus spécial sur l'ID
          if (user.containsKey('id')) {
            final userId = user['id'];
            print('\n🎯 === ANALYSE USER ID ===');
            print('User ID trouvé: OUI');
            print('User ID valeur: $userId');
            print('User ID type: ${userId?.runtimeType ?? 'null'}');
            print('User ID est null: ${userId == null}');

            if (userId != null) {
              if (userId is String) {
                print('User ID est String vide: ${userId.isEmpty}');
                final parsed = int.tryParse(userId);
                print('User ID peut être converti en int: ${parsed != null}');
                if (parsed != null) {
                  print('User ID converti: $parsed');
                  print('User ID > 0: ${parsed > 0}');
                }
              } else if (userId is int) {
                print('User ID > 0: ${userId > 0}');
              } else if (userId is double) {
                print('User ID > 0: ${userId > 0}');
                print('User ID comme int: ${userId.toInt()}');
              }
            }
          } else {
            print('\n❌ Pas de champ "id" dans user data');
            print('Champs disponibles dans user: ${user.keys.toList()}');
          }
        } else if (user != null) {
          print('User data n\'est pas un Map, type: ${user.runtimeType}');
          print('User data contenu: $user');
        }
      } else if (!foundUserData) {
        print('\n❌ Pas de champ "user" ou "student" dans la réponse');

        // Vérifier si l'ID est directement dans data
        if (data.containsKey('id')) {
          final directId = data['id'];
          print('\n🔍 ID trouvé directement dans data:');
          print('   Valeur: $directId');
          print('   Type: ${directId?.runtimeType ?? 'null'}');
        }
      }

      // Analyse des messages et erreurs
      if (data.containsKey('message')) {
        print('\n📝 Message: ${data['message']}');
      }

      if (data.containsKey('errors')) {
        print('\n❌ Erreurs: ${data['errors']}');
      }

    } else {
      print('⚠️  Response data n\'est pas un Map');
      print('Type: ${data?.runtimeType ?? 'null'}');
      print('Contenu: $data');
    }

    print('=====================================\n');
  }

  /// Logger pour les erreurs HTTP
  static void _logError(String method, String url, dynamic error) {
    print('\n❌ ===== [HTTP ERROR] =====');
    print('📍 Method: $method');
    print('🌐 URL: $url');
    print('📅 Time: ${DateTime.now().toIso8601String()}');
    print('💥 Error: $error');
    print('🔍 Error Type: ${error.runtimeType}');

    if (error.toString().contains('SocketException')) {
      print('🔗 Type d\'erreur: Problème de réseau/connexion');
    } else if (error.toString().contains('TimeoutException')) {
      print('⏱️  Type d\'erreur: Timeout de la requête');
    } else if (error.toString().contains('FormatException')) {
      print('📄 Type d\'erreur: Problème de format de données');
    }

    print('============================\n');
  }

  // ===============================
  // GESTION DES TOKENS
  // ===============================

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      print('🔐 [BaseApiService] Récupération token:');
      print('   Token présent: ${token != null}');
      if (token != null) {
        print('   Token length: ${token.length}');
        print('   Token preview: ${token.length > 20 ? '${token.substring(0, 20)}...' : token}');
      }

      return token;
    } catch (e) {
      print('❌ [BaseApiService] Erreur récupération token: $e');
      return null;
    }
  }

  static Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      print('✅ [BaseApiService] Token sauvegardé:');
      print('   Length: ${token.length}');
      print('   Preview: ${token.length > 20 ? '${token.substring(0, 20)}...' : token}');

      // Vérification immédiate
      final verification = prefs.getString('auth_token');
      print('🔍 [VERIFICATION] Token lu immédiatement: ${verification != null}');
    } catch (e) {
      print('❌ [BaseApiService] Erreur sauvegarde token: $e');
    }
  }

  static Future<void> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      print('🗑️  [BaseApiService] Token supprimé');
    } catch (e) {
      print('❌ [BaseApiService] Erreur suppression token: $e');
    }
  }

  // ===============================
  // CONSTRUCTION DES HEADERS
  // ===============================

  static Map<String, String> getHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    print('📋 [BaseApiService] Headers de base créés: $headers');
    return headers;
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final headers = getHeaders();
    final token = await getToken();

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
      print('🔐 [BaseApiService] Authorization header ajouté');
    } else {
      print('⚠️  [BaseApiService] Pas de token pour Authorization header');
    }

    return headers;
  }

  // ===============================
  // MÉTHODES HTTP AVEC DEBUG COMPLET
  // ===============================

  static Future<http.Response> get(
      String endpoint,
      {
        bool requireAuth = true,
        Map<String, String>? queryParams,
      }
      ) async {
    // Construire l'URL avec les query params si présents
    String url = '$baseUrl$endpoint';

    if (queryParams != null && queryParams.isNotEmpty) {
      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      url = '$url?$queryString';
    }

    try {
      final headers = requireAuth ? await getAuthHeaders() : getHeaders(includeAuth: false);

      // Log de la requête
      _logRequest('GET', url, headers: headers);

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      // Log de la réponse
      _logResponse(response, requestMethod: 'GET');

      return response;

    } catch (e) {
      _logError('GET', url, e);
      rethrow;
    }
  }

  static Future<http.Response> post(
      String endpoint,
      {
        Map<String, dynamic>? body,
        bool requireAuth = true
      }
      ) async {
    final url = '$baseUrl$endpoint';

    try {
      final headers = requireAuth ? await getAuthHeaders() : getHeaders(includeAuth: false);
      final jsonBody = body != null ? jsonEncode(body) : null;

      // Log de la requête
      _logRequest('POST', url, headers: headers, body: body);

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonBody,
      );

      // Log de la réponse
      _logResponse(response, requestMethod: 'POST');

      return response;

    } catch (e) {
      _logError('POST', url, e);
      rethrow;
    }
  }

  static Future<http.Response> put(
      String endpoint,
      {
        Map<String, dynamic>? body,
        bool requireAuth = true
      }
      ) async {
    final url = '$baseUrl$endpoint';

    try {
      final headers = requireAuth ? await getAuthHeaders() : getHeaders(includeAuth: false);
      final jsonBody = body != null ? jsonEncode(body) : null;

      // Log de la requête
      _logRequest('PUT', url, headers: headers, body: body);

      final response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonBody,
      );

      // Log de la réponse
      _logResponse(response, requestMethod: 'PUT');

      return response;

    } catch (e) {
      _logError('PUT', url, e);
      rethrow;
    }
  }

  static Future<http.Response> delete(
      String endpoint,
      {
        bool requireAuth = true,
        Map<String, dynamic>? body,
      }
      ) async {
    final url = '$baseUrl$endpoint';

    try {
      final headers = requireAuth ? await getAuthHeaders() : getHeaders(includeAuth: false);
      final jsonBody = body != null ? jsonEncode(body) : null;

      // Log de la requête
      _logRequest('DELETE', url, headers: headers, body: body);

      final response = await http.delete(
        Uri.parse(url),
        headers: headers,
        body: jsonBody,
      );

      // Log de la réponse
      _logResponse(response, requestMethod: 'DELETE');

      return response;

    } catch (e) {
      _logError('DELETE', url, e);
      rethrow;
    }
  }

  // ===============================
  // GESTION DES ERREURS (AMÉLIORÉE)
  // ===============================

  static String getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Requête invalide';
      case 401:
        return 'Non autorisé - Veuillez vous reconnecter';
      case 403:
        return 'Accès interdit';
      case 404:
        return 'Ressource non trouvée';
      case 422:
        return 'Données invalides';
      case 500:
        return 'Erreur du serveur';
      case 503:
        return 'Service temporairement indisponible';
      default:
        return 'Erreur inconnue';
    }
  }

  static Map<String, dynamic> handleApiError(http.Response response) {
    print('\n❌ [BaseApiService] === GESTION ERREUR API ===');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    try {
      final errorData = jsonDecode(response.body);
      print('Error Data Parsed: ${JsonEncoder.withIndent('  ').convert(errorData)}');

      return {
        'success': false,
        'message': errorData['message'] ?? getErrorMessage(response.statusCode),
        'errors': errorData['errors'] ?? {},
        'status_code': response.statusCode
      };
    } catch (e) {
      print('❌ Erreur parsing error response: $e');
      return {
        'success': false,
        'message': getErrorMessage(response.statusCode),
        'status_code': response.statusCode
      };
    }
  }

  static Map<String, dynamic> handleException(dynamic error) {
    print('\n❌ [BaseApiService] === GESTION EXCEPTION ===');
    print('Exception: $error');
    print('Type: ${error.runtimeType}');

    return {
      'success': false,
      'message': 'Erreur de connexion. Vérifiez votre connexion internet.',
      'error': error.toString()
    };
  }

  // ===============================
  // UTILITAIRES (AVEC DEBUG)
  // ===============================

  static Future<bool> checkConnection() async {
    print('\n🔍 [BaseApiService] Test de connexion...');

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard'),
        headers: getHeaders(includeAuth: false),
      ).timeout(const Duration(seconds: 10));

      final isConnected = response.statusCode == 200 || response.statusCode == 401;
      print('🔗 Connexion: ${isConnected ? 'OK' : 'ÉCHOUÉ'}');
      print('📊 Status: ${response.statusCode}');

      return isConnected;
    } catch (e) {
      print('❌ Pas de connexion internet: $e');
      return false;
    }
  }

  // ===============================
  // 🛠️  MÉTHODES DE DEBUG UTILITAIRES
  // ===============================

  /// Debug complet des informations du service
  static Future<void> debugServiceInfo() async {
    print('\n🔍 ===== [BaseApiService DEBUG] =====');
    print('🌐 Base URL: $baseUrl');

    // Test token
    final token = await getToken();
    print('🔐 Token présent: ${token != null}');
    if (token != null) {
      print('🔐 Token length: ${token.length}');
      print('🔐 Token preview: ${token.length > 30 ? '${token.substring(0, 30)}...' : token}');
    }

    // Test SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final authKeys = prefs.getKeys().where((key) =>
      key.contains('token') ||
          key.contains('auth') ||
          key.contains('student') ||
          key.contains('user')
      ).toList();
      print('🔑 Clés auth dans SharedPreferences: $authKeys');

      // Détails des clés importantes
      for (var key in authKeys) {
        final value = prefs.get(key);
        if (value is String && value.length > 50) {
          print('   $key: ${value.substring(0, 50)}... (${value.length} chars)');
        } else {
          print('   $key: $value (${value?.runtimeType})');
        }
      }

    } catch (e) {
      print('❌ Erreur lecture SharedPreferences: $e');
    }

    // Test connexion
    final hasConnection = await checkConnection();
    print('🔗 Connexion API: ${hasConnection ? 'OK' : 'ÉCHOUÉ'}');

    print('=====================================\n');
  }

  /// Test d'une requête spécifique
  static Future<void> testRequest(
      String endpoint,
      {
        String method = 'GET',
        Map<String, dynamic>? body,
        Map<String, String>? queryParams,
        bool requireAuth = true,
      }
      ) async {
    print('\n🧪 ===== [TEST REQUEST] =====');
    print('🎯 Testing $method $endpoint');
    print('🔐 Require Auth: $requireAuth');

    if (body != null) {
      print('📦 Body: ${JsonEncoder.withIndent('  ').convert(body)}');
    }

    if (queryParams != null) {
      print('🔍 Query Params: $queryParams');
    }

    try {
      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await get(endpoint, requireAuth: requireAuth, queryParams: queryParams);
          break;
        case 'POST':
          response = await post(endpoint, body: body, requireAuth: requireAuth);
          break;
        case 'PUT':
          response = await put(endpoint, body: body, requireAuth: requireAuth);
          break;
        case 'DELETE':
          response = await delete(endpoint, requireAuth: requireAuth, body: body);
          break;
        default:
          throw Exception('Méthode HTTP non supportée: $method');
      }

      print('✅ [TEST] Requête terminée avec succès');
      print('📊 Status: ${response.statusCode}');

    } catch (e) {
      print('❌ [TEST] Requête échouée: $e');
    }

    print('==============================\n');
  }
}