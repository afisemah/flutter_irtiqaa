import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

class AppHelpers {
  // ============================================
  // FORMATAGE DES DATES
  // ============================================

  static String formatDate(String? dateString, {String? format}) {
    if (dateString == null || dateString.isEmpty) return '';

    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat(format ?? AppConstants.dateFormat);
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }

  static String formatDateTime(String? dateTimeString, {String? format}) {
    if (dateTimeString == null || dateTimeString.isEmpty) return '';

    try {
      final dateTime = DateTime.parse(dateTimeString);
      final formatter = DateFormat(format ?? AppConstants.dateTimeFormat);
      return formatter.format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  static String formatTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return '';

    try {
      final time = DateTime.parse('1970-01-01 $timeString');
      final formatter = DateFormat(AppConstants.timeFormat);
      return formatter.format(time);
    } catch (e) {
      return timeString;
    }
  }

  static String timeAgo(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) return '';

    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays > 7) {
        return formatDate(dateTimeString);
      } else if (difference.inDays > 0) {
        return 'منذ ${difference.inDays} ${difference.inDays == 1 ? 'يوم' : 'أيام'}';
      } else if (difference.inHours > 0) {
        return 'منذ ${difference.inHours} ${difference.inHours == 1 ? 'ساعة' : 'ساعات'}';
      } else if (difference.inMinutes > 0) {
        return 'منذ ${difference.inMinutes} ${difference.inMinutes == 1 ? 'دقيقة' : 'دقائق'}';
      } else {
        return 'الآن';
      }
    } catch (e) {
      return dateTimeString;
    }
  }

  // ============================================
  // VALIDATION
  // ============================================

  static bool isValidEmail(String email) {
    return RegExp(AppConstants.emailRegex).hasMatch(email);
  }

  static bool isValidPhone(String phone) {
    return RegExp(AppConstants.phoneRegex).hasMatch(phone);
  }

  static bool isValidUsername(String username) {
    return RegExp(AppConstants.usernameRegex).hasMatch(username);
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    if (!isValidEmail(value)) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return 'كلمة المرور يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل';
    }
    if (value.length > AppConstants.maxPasswordLength) {
      return 'كلمة المرور يجب أن تكون أقل من ${AppConstants.maxPasswordLength} حرف';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }

  static String? validateLength(String? value, String fieldName, {int? min, int? max}) {
    if (value == null) return null;

    if (min != null && value.length < min) {
      return '$fieldName يجب أن يكون $min أحرف على الأقل';
    }
    if (max != null && value.length > max) {
      return '$fieldName يجب أن يكون أقل من $max حرف';
    }
    return null;
  }

  // ============================================
  // FORMATAGE DES TEXTES
  // ============================================

  static String formatPrice(double price, {String currency = 'د.ت'}) {
    if (price == 0) return 'مجاني';
    return '${price.toStringAsFixed(0)} $currency';
  }

  static String formatNumber(int number) {
    final formatter = NumberFormat.decimalPattern();
    return formatter.format(number);
  }

  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static String truncateText(String text, int maxLength, {String suffix = '...'}) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength - suffix.length) + suffix;
  }

  // ============================================
  // GESTION DES COULEURS
  // ============================================

  static Color getFormationTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'batch':
        return Color(AppConstants.appColors['batch_color']!);
      case 'session':
        return Color(AppConstants.appColors['session_color']!);
      case 'individual':
        return Color(AppConstants.appColors['individual_color']!);
      default:
        return Color(AppConstants.appColors['info_color']!);
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'approved':
        return Color(AppConstants.appColors['success_color']!);
      case 'pending':
      case 'upcoming':
        return Color(AppConstants.appColors['warning_color']!);
      case 'cancelled':
      case 'rejected':
        return Color(AppConstants.appColors['error_color']!);
      default:
        return Color(AppConstants.appColors['info_color']!);
    }
  }

  // ============================================
  // NAVIGATION ET DIALOGS
  // ============================================

  static void showSnackBar(BuildContext context, String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    showSnackBar(
      context,
      message,
      backgroundColor: Color(AppConstants.appColors['error_color']!),
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    showSnackBar(
      context,
      message,
      backgroundColor: Color(AppConstants.appColors['success_color']!),
    );
  }

  static Future<bool?> showConfirmDialog(
      BuildContext context,
      String title,
      String content, {
        String confirmText = 'تأكيد',
        String cancelText = 'إلغاء',
      }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  static void showLoadingDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(message),
            ],
          ],
        ),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  // ============================================
  // GESTION DES ERREURS
  // ============================================

  static String getErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    } else if (error is Map && error.containsKey('message')) {
      return error['message'];
    } else {
      return AppConstants.errorMessages['unknown_error']!;
    }
  }

  static void handleError(BuildContext context, dynamic error, {
    String? customMessage,
    void Function()? onRetry,
  }) {
    final message = customMessage ?? getErrorMessage(error);

    if (onRetry != null) {
      showSnackBar(
        context,
        message,
        backgroundColor: Color(AppConstants.appColors['error_color']!),
        action: SnackBarAction(
          label: 'إعادة المحاولة',
          textColor: Colors.white,
          onPressed: onRetry,
        ),
      );
    } else {
      showErrorSnackBar(context, message);
    }
  }

  // ============================================
  // UTILITAIRES DIVERS
  // ============================================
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

  static bool isToday(String? dateString) {
    if (dateString == null || dateString.isEmpty) return false;

    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    } catch (e) {
      return false;
    }
  }

  static bool isUpcoming(String? dateString) {
    if (dateString == null || dateString.isEmpty) return false;

    try {
      final date = DateTime.parse(dateString);
      return date.isAfter(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  static String getFormationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'batch':
        return '👥';
      case 'session':
        return '📹';
      case 'individual':
        return '👤';
      default:
        return '📚';
    }
  }

  // ============================================
  // FORMATAGE DES LISTES
  // ============================================

  static String joinArabicList(List<String> items) {
    if (items.isEmpty) return '';
    if (items.length == 1) return items.first;
    if (items.length == 2) return '${items[0]} و ${items[1]}';

    final lastItem = items.last;
    final otherItems = items.sublist(0, items.length - 1);
    return '${otherItems.join('، ')} و $lastItem';
  }

  static List<String> chunkText(String text, int chunkSize) {
    final chunks = <String>[];
    for (int i = 0; i < text.length; i += chunkSize) {
      chunks.add(text.substring(i, (i + chunkSize).clamp(0, text.length)));
    }
    return chunks;
  }
}