// theme/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors - Palette personnalisée
  static const Color darkBlue = Color(0xFF00639B);      // Bleu foncé principal
  static const Color khakiBrown = Color(0xFF96814A);    // Kaki/marron
  static const Color darkGreen = Color(0xFF11723B);     // Vert foncé
  static const Color nightBlue = Color(0xFF133C64);     // Bleu nuit
  static const Color darkGray = Color(0xFF29272B);      // Gris/noir foncé
  static const Color smokeyWhite = Color(0xFFF8F9FA);   // Blanc smokey background

  static ThemeData get lightTheme {
    return ThemeData(
      // Configuration principale des couleurs
      primarySwatch: createMaterialColor(darkBlue),
      primaryColor: darkBlue,
      scaffoldBackgroundColor: smokeyWhite,
      // backgroundColor is deprecated, removed
      canvasColor: Colors.white,
      fontFamily: 'Tajawal',

      // Color scheme complet
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: createMaterialColor(darkBlue),
        backgroundColor: smokeyWhite,
        brightness: Brightness.light,
      ).copyWith(
        secondary: khakiBrown,
        surface: Colors.white,
        background: smokeyWhite,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: darkGray,
        onBackground: darkGray,
        error: Colors.red[700]!,
        onError: Colors.white,
      ),

      // AppBar Theme - Style des barres d'application
      appBarTheme: AppBarTheme(
        backgroundColor: darkBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        shadowColor: darkBlue.withOpacity(0.3),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          fontFamily: 'Tajawal',
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
          size: 24,
        ),
        actionsIconTheme: IconThemeData(
          color: Colors.white,
          size: 24,
        ),
      ),

      // Button Themes - Styles des boutons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkBlue,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          elevation: 2,
          shadowColor: darkBlue.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkBlue,
          side: BorderSide(color: darkBlue, width: 2),
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Tajawal',
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: khakiBrown,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            fontFamily: 'Tajawal',
          ),
        ),
      ),

      // FloatingActionButton Theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: khakiBrown,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Input Decoration Theme - Style des champs de saisie
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: darkBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[700]!, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[700]!, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(
          color: darkGray.withOpacity(0.7),
          fontFamily: 'Tajawal',
        ),
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontFamily: 'Tajawal',
        ),
        prefixIconColor: khakiBrown,
        suffixIconColor: khakiBrown,
      ),

      // Card Theme - Style des cartes
      cardTheme: CardThemeData(
        elevation: 3,
        shadowColor: darkGray.withOpacity(0.1),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.symmetric(vertical: 4),
        clipBehavior: Clip.antiAlias,
      ),

      // BottomSheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.white,
        modalBackgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        clipBehavior: Clip.antiAlias,
        elevation: 8,
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: darkBlue,
          fontFamily: 'Tajawal',
        ),
        contentTextStyle: TextStyle(
          fontSize: 16,
          color: darkGray,
          fontFamily: 'Tajawal',
        ),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: Colors.grey[200],
        thickness: 1,
        space: 1,
      ),

      // Icon Theme
      iconTheme: IconThemeData(
        color: darkGray,
        size: 24,
      ),

      primaryIconTheme: IconThemeData(
        color: Colors.white,
        size: 24,
      ),

      // Text Theme - Styles de texte
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.2,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.3,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.3,
        ),
        headlineLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.4,
        ),
        headlineMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: darkGray,
          fontFamily: 'Tajawal',
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: darkGray.withOpacity(0.7),
          fontFamily: 'Tajawal',
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: darkGray,
          fontFamily: 'Tajawal',
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: darkGray,
          fontFamily: 'Tajawal',
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: darkGray.withOpacity(0.8),
          fontFamily: 'Tajawal',
        ),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: smokeyWhite,
        selectedColor: darkBlue.withOpacity(0.1),
        secondarySelectedColor: khakiBrown.withOpacity(0.1),
        labelStyle: TextStyle(
          color: darkGray,
          fontFamily: 'Tajawal',
        ),
        secondaryLabelStyle: TextStyle(
          color: Colors.white,
          fontFamily: 'Tajawal',
        ),
        brightness: Brightness.light,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),

      // SnackBar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkGray,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontFamily: 'Tajawal',
          fontSize: 14,
        ),
        actionTextColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: darkBlue,
        linearTrackColor: Colors.grey[200],
        circularTrackColor: Colors.grey[200],
      ),

      // TabBar Theme
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicator: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Tajawal',
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          fontFamily: 'Tajawal',
        ),
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return darkBlue;
          }
          return Colors.grey[400];
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return darkBlue.withOpacity(0.3);
          }
          return Colors.grey[300];
        }),
      ),

      // CheckBox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return darkGreen;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(Colors.white),
        overlayColor: MaterialStateProperty.all(darkGreen.withOpacity(0.1)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  // Gradient presets utilisant les couleurs de marque
  static LinearGradient get primaryGradient => LinearGradient(
    colors: [darkBlue, nightBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get accentGradient => LinearGradient(
    colors: [khakiBrown, khakiBrown.withOpacity(0.8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get successGradient => LinearGradient(
    colors: [darkGreen, darkGreen.withOpacity(0.8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get surfaceGradient => LinearGradient(
    colors: [Colors.white, smokeyWhite],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient get subtleGradient => LinearGradient(
    colors: [smokeyWhite, Colors.white],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Méthode utilitaire pour obtenir des couleurs de statut personnalisées
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'success':
      case 'active':
      case 'approved':
        return darkGreen;
      case 'warning':
      case 'pending':
      case 'in_progress':
        return khakiBrown;
      case 'error':
      case 'failed':
      case 'rejected':
        return Colors.red[700]!;
      case 'info':
      case 'ongoing':
      case 'draft':
        return darkBlue;
      case 'disabled':
      case 'inactive':
        return Colors.grey[600]!;
      default:
        return darkGray;
    }
  }

  // Méthode utilitaire pour créer des MaterialColor personnalisées
  static MaterialColor createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = <int, Color>{};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }

    strengths.forEach((strength) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    });

    return MaterialColor(color.value, swatch);
  }

  // Styles de BoxShadow prédéfinis
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: darkGray.withOpacity(0.1),
      spreadRadius: 1,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: darkGray.withOpacity(0.15),
      spreadRadius: 2,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get subtleShadow => [
    BoxShadow(
      color: darkGray.withOpacity(0.05),
      spreadRadius: 0,
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  // Styles de Border prédéfinis
  static Border get subtleBorder => Border.all(
    color: Colors.grey[200]!,
    width: 1,
  );

  static Border get accentBorder => Border.all(
    color: khakiBrown.withOpacity(0.3),
    width: 2,
  );

  static Border get primaryBorder => Border.all(
    color: darkBlue.withOpacity(0.3),
    width: 2,
  );
}

// Classe utilitaire pour les constantes de design
class DesignConstants {
  // Espacements
  static const double paddingXS = 4.0;
  static const double paddingSM = 8.0;
  static const double paddingMD = 16.0;
  static const double paddingLG = 24.0;
  static const double paddingXL = 32.0;

  // Rayons de bordure
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusCircular = 50.0;

  // Élévations
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationMax = 16.0;

  // Durées d'animation
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
}