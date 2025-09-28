import 'package:flutter/material.dart';

class AppConstants {
  // ============================================
  // CONFIGURATION API
  // ============================================

  static const String baseUrl = 'https://your-api-domain.com'; // Remplacez par votre URL
  static const Duration apiTimeout = Duration(seconds: 30);

  // Headers par défaut
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============================================
  // ENDPOINTS API
  // ============================================

  // Authentification
  static const String loginEndpoint = '/api/login';
  static const String registerEndpoint = '/api/register';
  static const String logoutEndpoint = '/api/logout';
  static const String profileEndpoint = '/api/profile';

  // Formations
  static const String batchesEndpoint = '/api/batches';
  static const String sessionsEndpoint = '/api/sessions';
  static const String individualsEndpoint = '/api/individual-trainings';
  static const String programsEndpoint = '/api/programs';

  // Recherche
  static const String searchEndpoint = '/api/search/formations';

  // Utilitaires
  static const String healthCheckEndpoint = '/api/health-check';
  static const String appConfigEndpoint = '/api/app-config';

  // ============================================
  // CLÉS DE STOCKAGE LOCAL
  // ============================================

  static const String authTokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userDataKey = 'user_data';
  static const String lastSyncKey = 'last_sync';
  static const String appConfigKey = 'app_config';

  // ============================================
  // MESSAGES D'ERREUR
  // ============================================

  static const Map<String, String> errorMessages = {
    'network_error': 'لا يوجد اتصال بالإنترنت',
    'server_error': 'خطأ في الخادم',
    'unauthorized': 'غير مصرح بالوصول',
    'forbidden': 'ممنوع الوصول',
    'not_found': 'المورد غير موجود',
    'validation_error': 'بيانات غير صحيحة',
    'unknown_error': 'حدث خطأ غير متوقع',
  };

  // ============================================
  // PARAMÈTRES DE L'APPLICATION
  // ============================================

  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  static const int cacheExpirationHours = 24;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Interface utilisateur
  static const double cardElevation = 2.0;
  static const double borderRadius = 12.0;
  static const double buttonHeight = 48.0;

  // ============================================
  // COULEURS DE L'APPLICATION
  // ============================================

  static const Map<String, int> appColors = {
    'batch_color': 0xFF2196F3,      // Blue
    'session_color': 0xFFFF9800,    // Orange
    'individual_color': 0xFF9C27B0, // Purple
    'success_color': 0xFF4CAF50,    // Green
    'error_color': 0xFFF44336,      // Red
    'warning_color': 0xFFFF9800,    // Orange
    'info_color': 0xFF2196F3,       // Blue
  };

  // ============================================
  // FORMATS DE DATE
  // ============================================

  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String apiDateTimeFormat = 'yyyy-MM-ddTHH:mm:ss';

  // ============================================
  // VALIDATION
  // ============================================

  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 32;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int maxNotesLength = 500;
  static const int maxDescriptionLength = 1000;

  // ============================================
  // TYPES DE FORMATIONS
  // ============================================

  static const Map<String, String> formationTypes = {
    'batch': 'دفعة جماعية',
    'session': 'جلسة تدريبية',
    'individual': 'تكوين فردي',
  };

  static const Map<String, String> experienceLevels = {
    'beginner': 'مبتدئ',
    'intermediate': 'متوسط',
    'advanced': 'متقدم',
  };

  static const Map<String, String> learningPaces = {
    'slow': 'بطيئة',
    'normal': 'عادية',
    'fast': 'سريعة',
  };

  static const Map<String, String> communicationPreferences = {
    'video': 'مكالمات فيديو فقط',
    'audio': 'مكالمات صوتية فقط',
    'both': 'كلاهما',
    'in_person': 'وجهاً لوجه',
  };

  static const Map<String, String> schedulePreferences = {
    'morning': 'صباحي (8-12)',
    'afternoon': 'بعد الظهر (12-17)',
    'evening': 'مسائي (17-21)',
    'flexible': 'مرن',
  };

  static const List<String> weekDays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  // ============================================
  // STATUTS
  // ============================================

  static const Map<String, String> formationStatuses = {
    'active': 'نشط',
    'upcoming': 'قادم',
    'completed': 'مكتمل',
    'cancelled': 'ملغي',
    'suspended': 'معلق',
  };

  static const Map<String, String> registrationStatuses = {
    'pending': 'في الانتظار',
    'approved': 'مقبول',
    'rejected': 'مرفوض',
    'cancelled': 'ملغي',
  };

  // ============================================
  // MÉTHODES UTILITAIRES
  // ============================================

  static String getFormationTypeDisplayName(String type) {
    return formationTypes[type] ?? type;
  }

  static String getExperienceLevelDisplayName(String level) {
    return experienceLevels[level] ?? level;
  }

  static String getLearningPaceDisplayName(String pace) {
    return learningPaces[pace] ?? pace;
  }

  static String getCommunicationPreferenceDisplayName(String preference) {
    return communicationPreferences[preference] ?? preference;
  }

  static String getSchedulePreferenceDisplayName(String schedule) {
    return schedulePreferences[schedule] ?? schedule;
  }

  static String getFormationStatusDisplayName(String status) {
    return formationStatuses[status] ?? status;
  }

  static String getRegistrationStatusDisplayName(String status) {
    return registrationStatuses[status] ?? status;
  }

  // ============================================
  // CONFIGURATION DES ANIMATIONS
  // ============================================

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // ============================================
  // CONFIGURATION DU CACHE
  // ============================================

  static const String cacheDir = 'app_cache';
  static const int maxCacheSize = 50 * 1024 * 1024; // 50 MB
  static const Duration cacheCleanupInterval = Duration(hours: 24);

  // ============================================
  // CONFIGURATION DES NOTIFICATIONS
  // ============================================

  static const String notificationChannelId = 'formations_channel';
  static const String notificationChannelName = 'إشعارات التكوينات';
  static const String notificationChannelDescription = 'إشعارات حول التكوينات والدورات';

  // ============================================
  // CONFIGURATION DE L'INTERFACE
  // ============================================

  static const EdgeInsets defaultPadding = EdgeInsets.all(16.0);
  static const EdgeInsets smallPadding = EdgeInsets.all(8.0);
  static const EdgeInsets largePadding = EdgeInsets.all(24.0);

  static const double defaultSpacing = 16.0;
  static const double smallSpacing = 8.0;
  static const double largeSpacing = 24.0;

  // ============================================
  // EXPRESSIONS RÉGULIÈRES
  // ============================================

  static const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}';
  static const String phoneRegex = r'^[0-9]{8,15}';
  static const String usernameRegex = r'^[a-zA-Z0-9_]{3,20}';
}