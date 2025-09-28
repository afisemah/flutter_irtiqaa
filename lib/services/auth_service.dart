// services/auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'base_api_service.dart';

/// Service pour la gestion de l'authentification avec ID étudiant et debug complet
class AuthService {

  // ===============================
  // INSCRIPTION
  // ===============================

  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    print('\n🚀 [AuthService] === DÉBUT INSCRIPTION ===');
    print('📧 Email: $email');
    print('👤 Name: $name');

    try {
      final response = await BaseApiService.post('/register',
          body: {
            'name': name,
            'email': email,
            'password': password,
          },
          requireAuth: false
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        // Sauvegarder le token si présent
        if (data['token'] != null) {
          await BaseApiService.saveToken(data['token']);
          print('✅ [AuthService] Token sauvegardé lors de l\'inscription');
        }

        // Sauvegarder l'ID étudiant
        if (data['student'] != null && data['student']['id'] != null) {

          print('🔍 [AuthService] Tentative sauvegarde Student ID: ${data['student']['id']}');
          await _saveStudentId(data['student']['id']);

          // Vérification immédiate
          final savedId = await getStudentId();
          print('🔍 [AuthService] Student ID après sauvegarde: $savedId');
        } else {
          print('❌ [AuthService] Pas de student.id dans la réponse d\'inscription');
        }

        // Sauvegarder les données utilisateur
        if (data['student'] != null) {
          await _saveStudentData(data['student']);
          print('✅ [AuthService] Données étudiant sauvegardées');
        }

        print('✅ [AuthService] === INSCRIPTION RÉUSSIE ===');
        return {
          'success': true,
          'message': data['message'] ?? 'Inscription réussie',
          'data': data
        };
      } else {
        print('❌ [AuthService] Inscription échouée - Status: ${response.statusCode}');
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('❌ [AuthService] Exception lors de l\'inscription: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // CONNEXION (AVEC DEBUG DÉTAILLÉ)
  // ===============================

  static Future<Map<String, dynamic>> login(String email, String password) async {
    print('\n🚀 [AuthService] === DÉBUT CONNEXION ===');
    print('📧 Email: $email');
    print('📅 Timestamp: ${DateTime.now().toIso8601String()}');

    try {
      // Appel API avec debug automatique via BaseApiService
      final response = await BaseApiService.post('/login',
          body: {
            'email': email,
            'password': password,
          },
          requireAuth: false
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('\n✅ [AuthService] === LOGIN API RÉUSSI ===');

        // Étape 1: Sauvegarder le token
        if (data['token'] != null) {
          await BaseApiService.saveToken(data['token']);
          print('✅ [AuthService] Token sauvegardé');
        } else {
          print('⚠️ [AuthService] Pas de token dans la réponse');
        }

        // Étape 2: Sauvegarder l'ID étudiant avec analyse détaillée
        print('\n🔍 [AuthService] === ANALYSE STUDENT ID ===');
        if (data['student'] != null && data['student']['id'] != null) {

          final studentId = data['student']['id'];
          print('🎯 Student ID trouvé: $studentId (${studentId.runtimeType})');

          await _saveStudentId(studentId);

          // Vérification immédiate avec plusieurs méthodes
          final savedId = await getStudentId();
          final hasValidId = await hasValidStudentId();

          print('🔍 Student ID sauvegardé: $savedId');
          print('🔍 Student ID valide: $hasValidId');

        } else if (data['student'] != null) {
          print('❌ Champ student présent mais pas de student.id');
          print('🔍 Contenu student: ${data['student']}');
          print('🔍 Clés dans student: ${data['student'].keys?.toList() ?? 'N/A'}');
        } else {
          print('❌ Pas de champ student dans la réponse');

          // Vérifier si l'ID est ailleurs
          if (data.containsKey('id')) {
            print('🔍 ID trouvé directement dans data: ${data['id']}');
            await _saveStudentId(data['id']);
          }
        }

        // Étape 3: Sauvegarder les données étudiant
        if (data['student'] != null) {

          await _saveStudentData(data['student']);
          print('✅ [AuthService] Données étudiant sauvegardées');
        }

        // Étape 4: Vérification finale
        print('\n📊 [AuthService] === VÉRIFICATION FINALE ===');
        await _verifyLoginSuccess();

        print('✅ [AuthService] === CONNEXION TERMINÉE ===\n');
        return {
          'success': true,
          'message': 'Connexion réussie',
          'data': data
        };
      } else {
        print('❌ [AuthService] Connexion échouée - Status: ${response.statusCode}');
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('❌ [AuthService] Exception lors de la connexion: $e');
      return BaseApiService.handleException(e);
    }
  }

  /// Vérification après login
  static Future<void> _verifyLoginSuccess() async {
    final token = await BaseApiService.getToken();
    final studentId = await getStudentId();
    final studentData = await _getCachedStudentData();
    final isAuth = await isAuthenticated();

    print('🔐 Token présent: ${token != null}');
    print('👤 Student ID: $studentId');
    print('📋 Student data: ${studentData != null}');
    print('✅ Authentifié: $isAuth');

    if (!isAuth) {
      print('⚠️ ATTENTION: L\'authentification finale a échoué');
      if (token == null) print('   - Pas de token');
      if (studentId == null) print('   - Pas de Student ID');
      if (studentData == null) print('   - Pas de données étudiant');
    }
  }

  // ===============================
  // DÉCONNEXION
  // ===============================

  static Future<bool> logout() async {
    print('\n🚪 [AuthService] === DÉBUT DÉCONNEXION ===');

    try {
      // Récupérer l'ID étudiant avant la déconnexion
      final studentId = await getStudentId();
      print('👤 [AuthService] Student ID pour déconnexion: $studentId');

      // Appel API logout avec l'ID étudiant
      final response = await BaseApiService.post('/logout',
          body: studentId != null ? {'student_id': studentId} : {}
      );

      // Nettoyer les données locales dans tous les cas
      await _clearLocalData();
      print('✅ [AuthService] Données locales nettoyées');

      final success = response.statusCode == 200;
      print('${success ? '✅' : '⚠️'} [AuthService] Déconnexion ${success ? 'réussie' : 'partielle'}');

      return success;
    } catch (e) {
      print('❌ [AuthService] Erreur lors de la déconnexion: $e');
      // Nettoyer quand même les données locales
      await _clearLocalData();
      return false;
    }
  }

  // ===============================
  // PROFIL ÉTUDIANT
  // ===============================

  static Future<Map<String, dynamic>?> getProfile() async {
    print('\n👤 [AuthService] Récupération du profil...');

    try {
      // Cache local d'abord
      final cachedData = await _getCachedStudentData();
      if (cachedData != null) {
        print('✅ [AuthService] Profil récupéré du cache');
        return cachedData;
      }

      // Récupérer l'ID étudiant pour l'appel API
      final studentId = await getStudentId();
      print('👤 [AuthService] Student ID pour profil: $studentId');

      // Appel API avec l'ID étudiant
      final response = await BaseApiService.get('/profile',
          queryParams: studentId != null ? {'student_id': studentId.toString()} : {}
      );

      if (response.statusCode == 200) {
        final studentData = jsonDecode(response.body);
        print('✅ [AuthService] Profil récupéré de l\'API');

        // Vérifier et sauvegarder l'ID étudiant si présent
        if (studentData['student'] != null && studentData['student']['id'] != null) {
          await _saveStudentId(studentData['student']['id']);
          print('🔄 [AuthService] Student ID mis à jour depuis le profil');
        } else if (studentData['id'] != null) {
          await _saveStudentId(studentData['id']);
          print('🔄 [AuthService] Student ID mis à jour depuis le profil (direct)');
        }

        // Sauvegarder en cache
        await _saveStudentData(studentData['student'] ?? studentData);
        return studentData;
      } else if (response.statusCode == 401) {
        print('❌ [AuthService] Token expiré, déconnexion automatique');
        await logout();
        return null;
      } else {
        print('❌ [AuthService] Erreur récupération profil: ${response.statusCode}');
        return null;
      }

      return null;
    } catch (e) {
      print('❌ [AuthService] Exception récupération profil: $e');
      return null;
    }
  }

  // ===============================
  // ✅ MÉTHODES POUR L'ID ÉTUDIANT (AVEC DEBUG)
  // ===============================

  /// Récupérer l'ID de l'étudiant connecté
  static Future<int?> getStudentId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentId = prefs.getInt('student_id');
      print('📋 [AuthService] Student ID récupéré: $studentId');
      return studentId;
    } catch (e) {
      print('❌ [AuthService] Erreur récupération student_id: $e');
      return null;
    }
  }

  /// Sauvegarder l'ID de l'étudiant avec conversion et debug complet
  static Future<void> _saveStudentId(dynamic studentId) async {
    print('\n💾 [AuthService] === SAUVEGARDE STUDENT ID ===');
    print('🎯 Valeur reçue: $studentId');
    print('🔍 Type reçu: ${studentId?.runtimeType ?? 'null'}');

    try {
      final prefs = await SharedPreferences.getInstance();

      // Conversion sécurisée vers int
      int? convertedId;

      if (studentId == null) {
        print('❌ Student ID est null - impossible à sauvegarder');
        return;
      } else if (studentId is int) {
        convertedId = studentId;
        print('✅ Student ID est déjà un int: $convertedId');
      } else if (studentId is String) {
        if (studentId.trim().isEmpty) {
          print('❌ Student ID est une string vide');
          return;
        }
        convertedId = int.tryParse(studentId.trim());
        print('🔄 Conversion String "$studentId" → int: $convertedId');
      } else if (studentId is double) {
        convertedId = studentId.toInt();
        print('🔄 Conversion double $studentId → int: $convertedId');
      } else {
        print('❌ Type de Student ID non supporté: ${studentId.runtimeType}');
        print('   Valeur: $studentId');
        return;
      }

      if (convertedId != null && convertedId > 0) {
        // Sauvegarde
        await prefs.setInt('student_id', convertedId);
        print('✅ Student ID sauvegardé: $convertedId');

        // Vérification immédiate avec plusieurs méthodes
        final verificationInt = prefs.getInt('student_id');
        final verificationString = prefs.getString('student_id');
        final verificationRaw = prefs.get('student_id');

        print('🔍 Vérifications immédiates:');
        print('   getInt: $verificationInt');
        print('   getString: $verificationString');
        print('   getRaw: $verificationRaw (${verificationRaw?.runtimeType})');

        if (verificationInt == convertedId) {
          print('✅ Vérification réussie - Student ID correctement sauvegardé');
        } else {
          print('❌ Vérification échouée - Problème de sauvegarde');
        }

      } else {
        print('❌ Student ID invalide après conversion: $convertedId');
        if (convertedId != null && convertedId <= 0) {
          print('   Raison: ID <= 0');
        }
      }
    } catch (e) {
      print('❌ Exception lors sauvegarde student_id: $e');
    }

    print('============================================\n');
  }

  /// Vérifier si l'utilisateur a un ID étudiant valide
  static Future<bool> hasValidStudentId() async {
    final studentId = await getStudentId();
    final isValid = studentId != null && studentId > 0;
    print('🔍 [AuthService] Student ID valide: $isValid (ID: $studentId)');
    return isValid;
  }

  /// Récupérer les informations complètes de l'étudiant
  static Future<Map<String, dynamic>?> getStudentInfo() async {
    print('\n📋 [AuthService] Récupération info étudiant...');

    try {
      final studentData = await _getCachedStudentData();
      final studentId = await getStudentId();

      if (studentData != null && studentId != null) {
        final studentInfo = {
          'id': studentId,
          'name': studentData['name'],
          'email': studentData['email'],
          'created_at': studentData['created_at'],
        };

        print('✅ [AuthService] Info étudiant compilées: $studentInfo');
        return studentInfo;
      }

      print('❌ [AuthService] Impossible de compiler les infos étudiant');
      print('   studentData: ${studentData != null}');
      print('   studentId: $studentId');
      return null;
    } catch (e) {
      print('❌ [AuthService] Exception info étudiant: $e');
      return null;
    }
  }

  // ===============================
  // VÉRIFICATION D'AUTHENTIFICATION (DEBUG COMPLET)
  // ===============================

  static Future<bool> isAuthenticated() async {
    print('\n🔐 [AuthService] === VÉRIFICATION AUTHENTIFICATION ===');

    try {
      // Étape 1: Vérifier token
      final token = await BaseApiService.getToken();
      print('🔑 Token présent: ${token != null}');

      // Étape 2: Vérifier Student ID
      final studentId = await getStudentId();
      print('👤 Student ID: $studentId');

      // Étape 3: Vérifications de base
      if (token == null) {
        print('❌ Échec: Pas de token');
        return false;
      }

      if (studentId == null) {
        print('❌ Échec: Pas de Student ID');
        return false;
      }

      // Étape 4: Test API pour vérifier le token
      print('🔍 Test de validité du token...');
      try {
        final profileData = await getProfile();
        final isValid = profileData != null;

        print('${isValid ? '✅' : '❌'} Token valide: $isValid');

        if (isValid) {
          print('✅ AUTHENTIFICATION RÉUSSIE');
        } else {
          print('❌ AUTHENTIFICATION ÉCHOUÉE - Token invalide');
        }

        return isValid;

      } catch (e) {
        print('❌ Erreur test token: $e');
        return false;
      }

    } catch (e) {
      print('❌ Exception vérification authentification: $e');
      return false;
    } finally {
      print('================================================\n');
    }
  }

  // ===============================
  // MÉTHODES PRIVÉES (AVEC DEBUG)
  // ===============================

  static Future<void> _saveStudentData(Map<String, dynamic> studentData) async {
    print('\n💾 [AuthService] === SAUVEGARDE STUDENT DATA ===');
    print('📦 Données reçues: ${JsonEncoder.withIndent('  ').convert(studentData)}');

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('student_data', jsonEncode(studentData));

      // Vérification immédiate
      final verification = prefs.getString('student_data');
      print('✅ Student data sauvegardées');
      print('🔍 Vérification: ${verification != null}');

    } catch (e) {
      print('❌ Erreur sauvegarde student data: $e');
    }
    print('===========================================\n');
  }

  static Future<Map<String, dynamic>?> _getCachedStudentData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentDataString = prefs.getString('student_data');

      if (studentDataString != null) {
        final studentData = jsonDecode(studentDataString);
        print('✅ [AuthService] Student data récupérées du cache');
        return studentData;
      }

      print('ℹ️ [AuthService] Pas de student data en cache');
      return null;
    } catch (e) {
      print('❌ [AuthService] Erreur récupération student data cache: $e');
      return null;
    }
  }

  static Future<void> _clearLocalData() async {
    print('\n🗑️ [AuthService] === NETTOYAGE DONNÉES LOCALES ===');

    try {
      final prefs = await SharedPreferences.getInstance();

      // Liste des clés à supprimer
      final keysToRemove = ['auth_token', 'student_data', 'student_id', 'cached_data'];

      for (String key in keysToRemove) {
        final existed = prefs.containsKey(key);
        await prefs.remove(key);
        print('${existed ? '✅' : 'ℹ️'} $key: ${existed ? 'supprimé' : 'n\'existait pas'}');
      }

      print('✅ Nettoyage terminé');

    } catch (e) {
      print('❌ Erreur nettoyage données: $e');
    }
    print('===============================================\n');
  }

  // ===============================
  // MÉTHODES SIMPLIFIÉES
  // ===============================

  static Future<bool> registerSimple(String name, String email, String password) async {
    final result = await register(name, email, password);
    return result['success'] == true;
  }

  static Future<bool> loginSimple(String email, String password) async {
    final result = await login(email, password);
    return result['success'] == true;
  }

  // ===============================
  // MISE À JOUR DU PROFIL
  // ===============================

  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    print('\n🔄 [AuthService] === MISE À JOUR PROFIL ===');

    try {
      // Récupérer l'ID étudiant
      final studentId = await getStudentId();
      if (studentId == null) {
        print('❌ [AuthService] Pas de Student ID pour la mise à jour');
        return {
          'success': false,
          'message': 'ID étudiant manquant'
        };
      }

      print('👤 [AuthService] Student ID pour mise à jour: $studentId');

      // Ajouter l'ID étudiant aux données
      final updateData = Map<String, dynamic>.from(profileData);
      updateData['student_id'] = studentId;

      print('📦 [AuthService] Données à mettre à jour: $updateData');

      // Appel API
      final response = await BaseApiService.post('/profile/update',
          body: updateData
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ [AuthService] Profil mis à jour avec succès');

        // Mettre à jour le cache avec les nouvelles données
        if (data['student'] != null) {
          await _saveStudentData(data['student']);
          print('🔄 [AuthService] Cache mis à jour');
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Profil mis à jour',
          'data': data
        };
      } else {
        print('❌ [AuthService] Erreur mise à jour profil: ${response.statusCode}');
        return BaseApiService.handleApiError(response);
      }
    } catch (e) {
      print('❌ [AuthService] Exception mise à jour profil: $e');
      return BaseApiService.handleException(e);
    }
  }

  // ===============================
  // ✅ MÉTHODES DE DEBUG COMPLÈTES
  // ===============================

  /// Debug rapide
  static Future<void> debugInfo() async {
    print('\n📊 [AuthService] === DEBUG INFO RAPIDE ===');

    final token = await BaseApiService.getToken();
    final studentId = await getStudentId();
    final studentData = await _getCachedStudentData();
    final isAuth = await isAuthenticated();

    print('🔐 Token: ${token != null}');
    print('👤 Student ID: $studentId');
    print('📋 Student data: ${studentData != null}');
    print('✅ Authentifié: $isAuth');

    print('==========================================\n');
  }

  /// Debug complet et détaillé
  static Future<void> debugInfoEnhanced() async {
    print('\n📊 [AuthService] === DEBUG INFO DÉTAILLÉ ===');

    try {
      // 1. SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final allKeys = prefs.getKeys();
      print('🔑 Toutes les clés: $allKeys');

      // 2. Analyse token
      final token = await BaseApiService.getToken();
      print('\n🔐 === ANALYSE TOKEN ===');
      print('Présent: ${token != null}');
      if (token != null) {
        print('Length: ${token.length}');
        print('Preview: ${token.length > 30 ? '${token.substring(0, 30)}...' : token}');
      }

      // 3. Analyse Student ID
      print('\n👤 === ANALYSE STUDENT ID ===');
      final studentIdInt = prefs.getInt('student_id');
      final studentIdString = prefs.getString('student_id');
      final studentIdRaw = prefs.get('student_id');

      print('getInt(): $studentIdInt');
      print('getString(): $studentIdString');
      print('get(): $studentIdRaw (${studentIdRaw?.runtimeType})');

      // 4. Analyse Student Data
      print('\n📋 === ANALYSE STUDENT DATA ===');
      final studentDataString = prefs.getString('student_data');
      print('String présent: ${studentDataString != null}');

      if (studentDataString != null) {
        try {
          final studentData = jsonDecode(studentDataString);
          print('Parsing: ✅');
          print('Contenu: ${JsonEncoder.withIndent('  ').convert(studentData)}');

          if (studentData['id'] != null) {
            print('ID dans student data: ${studentData['id']} (${studentData['id'].runtimeType})');
          }
        } catch (e) {
          print('Erreur parsing: $e');
          print('Raw string: ${studentDataString.length > 100 ? '${studentDataString.substring(0, 100)}...' : studentDataString}');
        }
      }

      // 5. Test authentification
      print('\n🔐 === TEST AUTHENTIFICATION ===');
      final isAuth = await isAuthenticated();
      print('Résultat final: $isAuth');

    } catch (e) {
      print('❌ Erreur dans debugInfoEnhanced: $e');
    }

    print('================================================\n');
  }

  /// Test complet du système de sauvegarde Student ID
  static Future<void> testStudentIdSaving() async {
    print('\n🧪 [AuthService] === TEST STUDENT ID SAVING ===');

    final testValues = [
      123,           // int
      "456",         // string valide
      "789.0",       // string avec .0
      789.5,         // double
      "invalid",     // string invalide
      "",            // string vide
      null,          // null
      0,             // zero
      -5,            // négatif
    ];

    for (var value in testValues) {
      print('\n--- Test avec: $value (${value?.runtimeType}) ---');
      await _saveStudentId(value);

      final result = await getStudentId();
      print('Résultat: $result');
      print('---');
    }

    print('\n🧪 Tests terminés\n');
  }

  /// Forcer un Student ID pour les tests
  static Future<void> forceSetStudentId(int id) async {
    print('\n🔧 [AuthService] Force Student ID: $id');
    await _saveStudentId(id);

    final verification = await getStudentId();
    print('🔍 Vérification: $verification');

    if (verification == id) {
      print('✅ Student ID forcé avec succès');
    } else {
      print('❌ Échec du forçage Student ID');
    }
  }

  // ===============================
  // 🛠️ MÉTHODES DE TEST AVANCÉES
  // ===============================

  /// Test complet du flow d'authentification
  static Future<void> debugCompleteFlow() async {
    print('\n🔬 [AuthService] === TEST FLOW COMPLET ===');

    // 1. État initial
    print('📊 ÉTAT INITIAL:');
    await debugInfo();

    // 2. Test des composants
    print('🧪 TEST DES COMPOSANTS:');
    await BaseApiService.debugServiceInfo();

    // 3. Test Student ID
    print('👤 TEST STUDENT ID:');
    await testStudentIdSaving();

    // 4. Résumé final
    print('📊 RÉSUMÉ FINAL:');
    await debugInfoEnhanced();

    print('🔬 Test flow terminé\n');
  }

  // ===============================
  // 🔧 MÉTHODES UTILITAIRES POUR API
  // ===============================

  /// Effectuer un appel API en s'assurant que l'ID étudiant est inclus
  static Future<http.Response> apiCallWithStudentId(
      String endpoint,
      {
        String method = 'GET',
        Map<String, dynamic>? body,
        Map<String, String>? queryParams,
      }
      ) async {
    print('\n🔧 [AuthService] === APPEL API AVEC STUDENT ID ===');

    try {
      // Récupérer l'ID étudiant
      final studentId = await getStudentId();
      if (studentId == null) {
        print('❌ [AuthService] Pas de Student ID disponible pour l\'appel API');
        throw Exception('Student ID manquant pour l\'appel API');
      }

      print('👤 [AuthService] Student ID à inclure: $studentId');

      // Préparer les paramètres selon la méthode HTTP
      if (method.toLowerCase() == 'get') {
        // Pour GET, ajouter l'ID aux paramètres de requête
        final params = queryParams ?? <String, String>{};
        params['student_id'] = studentId.toString();

        return await BaseApiService.get(endpoint, queryParams: params);
      } else {
        // Pour POST/PUT/DELETE, ajouter l'ID au body
        final requestBody = body ?? <String, dynamic>{};
        requestBody['student_id'] = studentId;

        switch (method.toLowerCase()) {
          case 'post':
            return await BaseApiService.post(endpoint, body: requestBody);
          case 'put':
            return await BaseApiService.put(endpoint, body: requestBody);
          case 'delete':
            return await BaseApiService.delete(endpoint, body: requestBody);
          default:
            throw Exception('Méthode HTTP non supportée: $method');
        }
      }
    } catch (e) {
      print('❌ [AuthService] Erreur appel API avec Student ID: $e');
      rethrow;
    }
  }

  /// Effectuer un appel API GET avec l'ID étudiant
  static Future<http.Response> apiGet(String endpoint, {Map<String, String>? queryParams}) async {
    return await apiCallWithStudentId(endpoint, method: 'GET', queryParams: queryParams);
  }

  /// Effectuer un appel API POST avec l'ID étudiant
  static Future<http.Response> apiPost(String endpoint, {Map<String, dynamic>? body}) async {
    return await apiCallWithStudentId(endpoint, method: 'POST', body: body);
  }

  /// Effectuer un appel API PUT avec l'ID étudiant
  static Future<http.Response> apiPut(String endpoint, {Map<String, dynamic>? body}) async {
    return await apiCallWithStudentId(endpoint, method: 'PUT', body: body);
  }

  /// Effectuer un appel API DELETE avec l'ID étudiant
  static Future<http.Response> apiDelete(String endpoint, {Map<String, dynamic>? body}) async {
    return await apiCallWithStudentId(endpoint, method: 'DELETE', body: body);
  }
}