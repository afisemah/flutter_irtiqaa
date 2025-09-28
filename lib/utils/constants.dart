// utils/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // Application Info
  static const String appName = 'إرتقاء - منصة التعلم الإلكتروني';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'منصة تعليمية شاملة للطلاب';

  // API Configuration - CORRECTED URL
  static const String baseUrl = 'http://irtiqaa.infosmile17.com/api';

  // Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String settingsKey = 'app_settings';
  static const String cacheKey = 'cached_data';
  static const String lastSyncKey = 'last_sync_timestamp';

  // Brand Colors (matching your theme)
  static const int darkBlueValue = 0xFF00639B;     // Bleu foncé principal
  static const int khakiBrownValue = 0xFF96814A;   // Kaki/marron
  static const int darkGreenValue = 0xFF11723B;    // Vert foncé
  static const int nightBlueValue = 0xFF133C64;    // Bleu nuit
  static const int darkGrayValue = 0xFF29272B;     // Gris/noir foncé
  static const int smokeyWhiteValue = 0xFFF8F9FA;  // Blanc smokey background

  // Color Objects
  static const Color darkBlue = Color(darkBlueValue);
  static const Color khakiBrown = Color(khakiBrownValue);
  static const Color darkGreen = Color(darkGreenValue);
  static const Color nightBlue = Color(nightBlueValue);
  static const Color darkGray = Color(darkGrayValue);
  static const Color smokeyWhite = Color(smokeyWhiteValue);

  // Semantic Colors
  static const int primaryColorValue = darkBlueValue;
  static const int accentColorValue = khakiBrownValue;
  static const int successColorValue = darkGreenValue;
  static const int surfaceColorValue = smokeyWhiteValue;

  // API Endpoints - CORRECTED TO MATCH YOUR PHP ROUTES
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  static const String logoutEndpoint = '/logout';
  static const String profileEndpoint = '/profile';
  static const String dashboardEndpoint = '/dashboard';
  static const String batchesEndpoint = '/batches';
  static const String sessionsEndpoint = '/sessions';
  static const String individualTrainingsEndpoint = '/individual-trainings';
  static const String todayLessonsEndpoint = '/lessons/today';
  static const String todayPageDataEndpoint = '/today-page-data';

  // Route Names
  static const String homeRoute = '/';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String dashboardRoute = '/dashboard';
  static const String todayCourseRoute = '/today-course';
  static const String sessionsRoute = '/sessions';
  static const String calendarRoute = '/calendar';
  static const String profileRoute = '/profile';

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 400);
  static const Duration longAnimationDuration = Duration(milliseconds: 600);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;

  // Text Sizes
  static const double titleFontSize = 24.0;
  static const double headingFontSize = 20.0;
  static const double bodyFontSize = 16.0;
  static const double captionFontSize = 14.0;
  static const double smallFontSize = 12.0;

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  // Cache Settings
  static const Duration cacheValidityDuration = Duration(minutes: 5);
  static const Duration shortCacheValidityDuration = Duration(minutes: 2);
  static const Duration longCacheValidityDuration = Duration(minutes: 15);

  // Network Settings
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const int maxRetryAttempts = 3;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Messages d'erreur en arabe
  static const String connectionErrorMessage = 'خطأ في الاتصال. تحقق من الإنترنت وحاول مرة أخرى';
  static const String unknownErrorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى';
  static const String validationErrorMessage = 'يرجى التحقق من البيانات المدخلة';
  static const String sessionExpiredMessage = 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى';

  // Messages de succès en arabe
  static const String loginSuccessMessage = 'تم تسجيل الدخول بنجاح';
  static const String registerSuccessMessage = 'تم إنشاء الحساب بنجاح';
  static const String logoutSuccessMessage = 'تم تسجيل الخروج بنجاح';
  static const String updateSuccessMessage = 'تم التحديث بنجاح';

  // Regex Patterns
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String phonePattern = r'^[\+]?[0-9]{8,15}$';
  static const String namePattern = r'^[a-zA-Zأ-ي\s]{2,50}$';

  // File Upload
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'gif'];
  static const List<String> allowedDocumentFormats = ['pdf', 'doc', 'docx'];

  // Notification Settings
  static const String notificationChannelId = 'student_app_notifications';
  static const String notificationChannelName = 'إشعارات التطبيق';
  static const String notificationChannelDescription = 'إشعارات عامة من التطبيق';

  // Social Media (if needed)
  static const String facebookUrl = 'https://facebook.com/irtiqaa';
  static const String twitterUrl = 'https://twitter.com/irtiqaa';
  static const String instagramUrl = 'https://instagram.com/irtiqaa';
  static const String linkedinUrl = 'https://linkedin.com/company/irtiqaa';

  // Helper Methods

  /// Construire l'URL complète pour un endpoint
  static String getApiUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  /// Vérifier si l'email est valide
  static bool isValidEmail(String email) {
    return RegExp(emailPattern).hasMatch(email);
  }

  /// Vérifier si le numéro de téléphone est valide
  static bool isValidPhone(String phone) {
    return RegExp(phonePattern).hasMatch(phone);
  }

  /// Vérifier si le nom est valide
  static bool isValidName(String name) {
    return name.trim().length >= minNameLength &&
        name.trim().length <= maxNameLength &&
        RegExp(namePattern).hasMatch(name);
  }

  /// Vérifier si le mot de passe est valide
  static bool isValidPassword(String password) {
    return password.length >= minPasswordLength &&
        password.length <= maxPasswordLength;
  }

  /// Formatter les nombres avec séparateurs
  static String formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }

  /// Obtenir la salutation selon l'heure
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'صباح الخير';
    } else if (hour < 17) {
      return 'مساء الخير';
    } else {
      return 'مساء الخير';
    }
  }

  /// Obtenir la couleur selon le type d'activité
  static Color getActivityColor(String type) {
    switch (type.toLowerCase()) {
      case 'course':
      case 'درس':
        return darkBlue;
      case 'session':
      case 'جلسة':
        return darkGreen;
      case 'workshop':
      case 'ورشة':
        return khakiBrown;
      case 'exam':
      case 'امتحان':
        return Colors.red.shade700;
      case 'assignment':
      case 'واجب':
        return nightBlue;
      default:
        return darkGray;
    }
  }

  /// Obtenir l'icône selon le type d'activité
  static IconData getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'course':
      case 'درس':
        return Icons.school;
      case 'session':
      case 'جلسة':
        return Icons.video_call;
      case 'workshop':
      case 'ورشة':
        return Icons.build;
      case 'exam':
      case 'امتحان':
        return Icons.quiz;
      case 'assignment':
      case 'واجب':
        return Icons.assignment;
      case 'meeting':
      case 'لقاء':
        return Icons.people;
      default:
        return Icons.event;
    }
  }
}