import 'package:flutter/material.dart';
import '../models/formation_models.dart';
import '../services/formation_service.dart';

class FormationProvider extends ChangeNotifier {
  // ============================================
  // ÉTAT DE L'APPLICATION
  // ============================================

  // Listes des formations
  List<BatchFormation> _availableBatches = [];
  List<BatchFormation> _registeredBatches = [];
  List<SessionFormation> _availableSessions = [];
  List<SessionFormation> _registeredSessions = [];
  List<IndividualTraining> _availableIndividuals = [];
  List<IndividualTraining> _registeredIndividuals = [];
  List<FormationProgram> _programs = [];

  // États de chargement
  bool _isLoadingBatches = false;
  bool _isLoadingSessions = false;
  bool _isLoadingIndividuals = false;
  bool _isLoadingPrograms = false;
  bool _isRegistering = false;

  // Erreurs
  String? _error;

  // Recherche
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  String _lastSearchQuery = '';

  // ============================================
  // GETTERS
  // ============================================

  List<BatchFormation> get availableBatches => _availableBatches;
  List<BatchFormation> get registeredBatches => _registeredBatches;
  List<SessionFormation> get availableSessions => _availableSessions;
  List<SessionFormation> get registeredSessions => _registeredSessions;
  List<IndividualTraining> get availableIndividuals => _availableIndividuals;
  List<IndividualTraining> get registeredIndividuals => _registeredIndividuals;
  List<FormationProgram> get programs => _programs;

  bool get isLoadingBatches => _isLoadingBatches;
  bool get isLoadingSessions => _isLoadingSessions;
  bool get isLoadingIndividuals => _isLoadingIndividuals;
  bool get isLoadingPrograms => _isLoadingPrograms;
  bool get isRegistering => _isRegistering;
  bool get isLoading => _isLoadingBatches || _isLoadingSessions || _isLoadingIndividuals || _isLoadingPrograms;

  String? get error => _error;

  List<dynamic> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String get lastSearchQuery => _lastSearchQuery;

  // ============================================
  // MÉTHODES POUR LES BATCHES
  // ============================================

  Future<void> loadBatches() async {
    _isLoadingBatches = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.getBatches();

      if (response.success) {
        _availableBatches = response.data!['available_batches'];
        _registeredBatches = response.data!['registered_batches'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل الدفعات';
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل الدفعات: ${e.toString()}';
    }
    _isLoadingBatches = false;
    notifyListeners();
  }

  Future<BatchFormation?> getBatchDetails(int batchId) async {
    try {
      final response = await FormationService.getBatchDetails(batchId);
      if (response.success) {
        return response.data!['batch'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل تفاصيل الدفعة';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل تفاصيل الدفعة: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> registerToBatch(int batchId, RegistrationRequest request) async {
    _isRegistering = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.registerToBatch(batchId, request);

      if (response.success) {
        await loadBatches(); // Recharger les données après inscription
        return true;
      } else {
        _error = response.message ?? response.errors?.join(', ') ?? 'حدث خطأ أثناء التسجيل';
        return false;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء التسجيل: ${e.toString()}';
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  bool isRegisteredToBatch(int batchId) {
    return _registeredBatches.any((batch) => batch.batchId == batchId);
  }

  // ============================================
  // MÉTHODES POUR LES SESSIONS
  // ============================================

  Future<void> loadSessions() async {
    _isLoadingSessions = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.getSessions();

      if (response.success) {
        _availableSessions = response.data!['available_sessions'];
        _registeredSessions = response.data!['registered_sessions'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل الجلسات';
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل الجلسات: ${e.toString()}';
    }

    _isLoadingSessions = false;
    notifyListeners();
  }

  Future<SessionFormation?> getSessionDetails(int sessionId) async {
    try {
      final response = await FormationService.getSessionDetails(sessionId);
      if (response.success) {
        return response.data!['session'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل تفاصيل الجلسة';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل تفاصيل الجلسة: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> registerToSession(int sessionId, RegistrationRequest request) async {
    _isRegistering = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.registerToSession(sessionId, request);

      if (response.success) {
        await loadSessions(); // Recharger les données après inscription
        return true;
      } else {
        _error = response.message ?? response.errors?.join(', ') ?? 'حدث خطأ أثناء التسجيل';
        return false;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء التسجيل: ${e.toString()}';
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  bool isRegisteredToSession(int sessionId) {
    return _registeredSessions.any((session) => session.sessionId == sessionId);
  }

  // ============================================
  // MÉTHODES POUR LES FORMATIONS INDIVIDUELLES
  // ============================================

  Future<void> loadIndividualTrainings() async {
    _isLoadingIndividuals = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.getIndividualTrainings();

      if (response.success) {
        _availableIndividuals = response.data!['available_individuals'];
        _registeredIndividuals = response.data!['registered_individuals'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل التكوينات الفردية';
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل التكوينات الفردية: ${e.toString()}';
    }

    _isLoadingIndividuals = false;
    notifyListeners();
  }

  Future<IndividualTraining?> getIndividualTrainingDetails(int individualId) async {
    try {
      final response = await FormationService.getIndividualTrainingDetails(individualId);
      if (response.success) {
        return response.data!['individual'];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل تفاصيل التكوين الفردي';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل تفاصيل التكوين الفردي: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  Future<bool> registerToIndividualTraining(int individualId, RegistrationRequest request) async {
    _isRegistering = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.registerToIndividualTraining(individualId, request);

      if (response.success) {
        await loadIndividualTrainings(); // Recharger les données après inscription
        return true;
      } else {
        _error = response.message ?? response.errors?.join(', ') ?? 'حدث خطأ أثناء التسجيل';
        return false;
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء التسجيل: ${e.toString()}';
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  bool isRegisteredToIndividual(int individualId) {
    return _registeredIndividuals.any((individual) => individual.individualId == individualId);
  }

  // ============================================
  // MÉTHODES POUR LES PROGRAMMES
  // ============================================

  Future<void> loadPrograms() async {
    _isLoadingPrograms = true;
    _error = null;
    notifyListeners();

    try {
      final response = await FormationService.getPrograms();

      if (response.success) {
        _programs = response.data!;
      } else {
        _error = response.message ?? 'حدث خطأ أثناء تحميل البرامج';
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل البرامج: ${e.toString()}';
    }

    _isLoadingPrograms = false;
    notifyListeners();
  }

  // ============================================
  // MÉTHODES DE RECHERCHE
  // ============================================

  Future<void> searchAllFormations(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _isSearching = true;
    _lastSearchQuery = query;
    notifyListeners();

    try {
      final response = await FormationService.searchAllFormations(query);

      if (response.success) {
        _searchResults = [
          ...response.data!['batches'],
          ...response.data!['sessions'],
          ...response.data!['individuals'],
        ];
      } else {
        _error = response.message ?? 'حدث خطأ أثناء البحث';
        _searchResults = [];
      }
    } catch (e) {
      _error = 'حدث خطأ أثناء البحث: ${e.toString()}';
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    _lastSearchQuery = '';
    _isSearching = false;
    notifyListeners();
  }

  // ============================================
  // MÉTHODES UTILITAIRES
  // ============================================

  Future<void> loadAllData() async {
    await Future.wait([
      loadBatches(),
      loadSessions(),
      loadIndividualTrainings(),
      loadPrograms(),
    ]);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Méthodes pour obtenir des formations par programme
  List<BatchFormation> getBatchesByProgram(int programId) {
    return _availableBatches.where((batch) => batch.programId == programId).toList();
  }

  List<SessionFormation> getSessionsByProgram(int programId) {
    return _availableSessions.where((session) => session.programId == programId).toList();
  }

  List<IndividualTraining> getIndividualsByProgram(int programId) {
    return _availableIndividuals.where((individual) => individual.programId == programId).toList();
  }

  // Statistiques
  int get totalAvailableFormations =>
      _availableBatches.length + _availableSessions.length + _availableIndividuals.length;

  int get totalRegisteredFormations =>
      _registeredBatches.length + _registeredSessions.length + _registeredIndividuals.length;

  // Nouvelles méthodes pour l'état des inscriptions
  List<BatchFormation> get openForRegistrationBatches =>
      _availableBatches.where((batch) => batch.isRegistrationOpen).toList();

  List<SessionFormation> get openForRegistrationSessions =>
      _availableSessions.where((session) => session.isRegistrationOpen).toList();

  List<IndividualTraining> get openForRegistrationIndividuals =>
      _availableIndividuals.where((individual) => individual.isRegistrationOpen).toList();

  // Formations complétées
  List<BatchFormation> get completedBatches =>
      _registeredBatches.where((batch) => batch.isCompleted).toList();

  List<SessionFormation> get completedSessions =>
      _registeredSessions.where((session) => session.isCompleted).toList();

  List<IndividualTraining> get completedIndividuals =>
      _registeredIndividuals.where((individual) => individual.isCompleted).toList();

  // Vérifier la connectivité
  Future<bool> checkApiConnectivity() async {
    try {
      return await FormationService.checkApiHealth();
    } catch (e) {
      return false;
    }
  }

  // Méthode pour rafraîchir toutes les données
  Future<void> refreshAllData() async {
    clearError();
    await loadAllData();
  }

  // Méthode pour obtenir le programme par ID
  FormationProgram? getProgramById(int programId) {
    try {
      return _programs.firstWhere((program) => program.programId == programId);
    } catch (e) {
      return null;
    }
  }

  // Méthode pour vérifier si une formation est disponible pour inscription
  bool canRegisterToFormation(dynamic formation) {
    if (formation is BatchFormation) {
      return formation.isRegistrationOpen && formation.isActive && !isRegisteredToBatch(formation.batchId);
    } else if (formation is SessionFormation) {
      return formation.isRegistrationOpen && formation.isActive && !isRegisteredToSession(formation.sessionId);
    } else if (formation is IndividualTraining) {
      return formation.isRegistrationOpen && formation.isActive && !isRegisteredToIndividual(formation.individualId);
    }
    return false;
  }

  Future getRegistrationDetails(int getFormationId, FormationType formationType) async {}

  Future unregister(registrationId, String s) async {}
}