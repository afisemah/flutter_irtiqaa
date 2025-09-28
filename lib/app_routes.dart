import 'package:flutter/material.dart';
import 'screens/formations_list_screen.dart';
import 'screens/formation_details_screen.dart';
import 'screens/registration_screen.dart';
import 'models/formation_models.dart';

class AppRoutes {
  // ============================================
  // NOMS DES ROUTES
  // ============================================

  static const String home = '/';
  static const String formationsList = '/formations';
  static const String formationDetails = '/formation-details';
  static const String registration = '/registration';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String myRegistrations = '/my-registrations';

  // ============================================
  // CONFIGURATION DES ROUTES
  // ============================================

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      home: (context) => const FormationsListScreen(),
      formationsList: (context) => const FormationsListScreen(),
    };
  }

  // ============================================
  // GÉNÉRATEUR DE ROUTES DYNAMIQUES
  // ============================================

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case formationDetails:
        final args = settings.arguments as FormationDetailsArguments?;
        if (args != null) {
          return MaterialPageRoute(
            builder: (context) => FormationDetailsScreen(
              formation: args.formation,
              formationType: args.formationType,
            ),
            settings: settings,
          );
        }
        return _errorRoute();

      case registration:
        final args = settings.arguments as RegistrationArguments?;
        if (args != null) {
          return MaterialPageRoute(
            builder: (context) => RegistrationScreen(
              formationId: args.formationId,
              formationType: args.formationType,
              formationName: args.formationName,
            ),
            settings: settings,
          );
        }
        return _errorRoute();

      default:
        return _errorRoute();
    }
  }

  // ============================================
  // ROUTE D'ERREUR
  // ============================================

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('خطأ'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              SizedBox(height: 16),
              Text(
                'الصفحة غير موجودة',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // MÉTHODES DE NAVIGATION
  // ============================================

  static Future<void> navigateToFormationDetails(
      BuildContext context,
      dynamic formation,
      FormationType formationType,
      ) {
    return Navigator.pushNamed(
      context,
      formationDetails,
      arguments: FormationDetailsArguments(
        formation: formation,
        formationType: formationType,
      ),
    );
  }

  static Future<void> navigateToRegistration(
      BuildContext context,
      int formationId,
      FormationType formationType,
      String formationName,
      ) {
    return Navigator.pushNamed(
      context,
      registration,
      arguments: RegistrationArguments(
        formationId: formationId,
        formationType: formationType,
        formationName: formationName,
      ),
    );
  }

  static void navigateBack(BuildContext context, [dynamic result]) {
    Navigator.pop(context, result);
  }

  static void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      home,
          (route) => false,
    );
  }

  // ============================================
  // NAVIGATION AVEC VÉRIFICATIONS
  // ============================================

  static Future<bool> navigateWithPermissionCheck(
      BuildContext context,
      String routeName, {
        Object? arguments,
      }) async {
    if (NavigationMiddleware.canNavigateToRoute(routeName, context)) {
      Navigator.pushNamed(context, routeName, arguments: arguments);
      return true;
    } else {
      NavigationMiddleware.handleUnauthorizedAccess(context);
      return false;
    }
  }
}

// ============================================
// CLASSES D'ARGUMENTS POUR LES ROUTES
// ============================================

class FormationDetailsArguments {
  final dynamic formation;
  final FormationType formationType;

  FormationDetailsArguments({
    required this.formation,
    required this.formationType,
  });
}

class RegistrationArguments {
  final int formationId;
  final FormationType formationType;
  final String formationName;

  RegistrationArguments({
    required this.formationId,
    required this.formationType,
    required this.formationName,
  });
}

// ============================================
// MIDDLEWARE DE NAVIGATION
// ============================================

class NavigationMiddleware {
  static bool canNavigateToRoute(String routeName, BuildContext context) {
    // Logique de vérification des permissions
    switch (routeName) {
      case AppRoutes.registration:
        return _isUserLoggedIn(context);
      case AppRoutes.profile:
      case AppRoutes.myRegistrations:
        return _isUserLoggedIn(context);
      default:
        return true;
    }
  }

  static bool _isUserLoggedIn(BuildContext context) {
    // TODO: Implémentez votre logique d'authentification ici
    // Par exemple, vérifier le token dans SharedPreferences
    return true; // Pour l'instant, supposons que l'utilisateur est toujours connecté
  }

  static void handleUnauthorizedAccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الدخول مطلوب'),
        content: const Text('يجب تسجيل الدخول للوصول إلى هذه الصفحة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Naviguer vers la page de connexion
              // Navigator.pushNamed(context, '/login');
            },
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }
}

// ============================================
// OBSERVATEUR DE NAVIGATION
// ============================================

class AppNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logNavigation('PUSH', route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logNavigation('POP', route.settings.name);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _logNavigation('REMOVE', route.settings.name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logNavigation('REPLACE', newRoute?.settings.name, oldRoute?.settings.name);
  }

  void _logNavigation(String action, String? routeName, [String? oldRouteName]) {
    if (routeName != null) {
      debugPrint('Navigation $action: $routeName');
      if (oldRouteName != null) {
        debugPrint('  Previous route: $oldRouteName');
      }
    }
  }
}

// ============================================
// GESTIONNAIRE DE LIENS PROFONDS
// ============================================

class DeepLinkHandler {
  static Route<dynamic>? handleDeepLink(String link) {
    final uri = Uri.parse(link);
    final path = uri.path;
    final queryParams = uri.queryParameters;

    switch (path) {
      case '/formation':
        final formationId = int.tryParse(queryParams['id'] ?? '');
        final type = queryParams['type'];

        if (formationId != null && type != null) {
          final formationType = _parseFormationType(type);
          if (formationType != null) {
            // Retourner vers la liste avec un paramètre pour naviguer vers les détails
            return MaterialPageRoute(
              builder: (context) => const FormationsListScreen(),
              settings: RouteSettings(
                name: AppRoutes.formationsList,
                arguments: {
                  'autoNavigate': true,
                  'formationId': formationId,
                  'formationType': formationType,
                },
              ),
            );
          }
        }
        break;

      case '/register':
        final formationId = int.tryParse(queryParams['formation_id'] ?? '');
        final type = queryParams['type'];
        final name = queryParams['name'];

        if (formationId != null && type != null && name != null) {
          final formationType = _parseFormationType(type);
          if (formationType != null) {
            return MaterialPageRoute(
              builder: (context) => RegistrationScreen(
                formationId: formationId,
                formationType: formationType,
                formationName: name,
              ),
              settings: RouteSettings(
                name: AppRoutes.registration,
              ),
            );
          }
        }
        break;

      default:
        return MaterialPageRoute(
          builder: (context) => const FormationsListScreen(),
          settings: const RouteSettings(name: AppRoutes.home),
        );
    }

    return null;
  }

  static FormationType? _parseFormationType(String type) {
    switch (type.toLowerCase()) {
      case 'batch':
        return FormationType.batch;
      case 'session':
        return FormationType.session;
      case 'individual':
        return FormationType.individual;
      default:
        return null;
    }
  }

  static String generateDeepLink(String path, Map<String, String> params) {
    final uri = Uri(
      scheme: 'https',
      host: 'academy.com', // Remplacez par votre domaine
      path: path,
      queryParameters: params,
    );
    return uri.toString();
  }

  // Méthodes utilitaires pour générer des liens spécifiques
  static String generateFormationLink(int formationId, FormationType type) {
    return generateDeepLink('/formation', {
      'id': formationId.toString(),
      'type': type.name,
    });
  }

  static String generateRegistrationLink(
      int formationId,
      FormationType type,
      String name,
      ) {
    return generateDeepLink('/register', {
      'formation_id': formationId.toString(),
      'type': type.name,
      'name': name,
    });
  }
}

// ============================================
// ANIMATIONS DE TRANSITION PERSONNALISÉES
// ============================================

class SlideTransitionRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Offset begin;
  final Offset end;

  SlideTransitionRoute({
    required this.page,
    this.begin = const Offset(1.0, 0.0),
    this.end = Offset.zero,
    RouteSettings? settings,
  }) : super(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: begin,
          end: end,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        )),
        child: child,
      );
    },
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
  );
}

class FadeTransitionRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadeTransitionRoute({
    required this.page,
    RouteSettings? settings,
  }) : super(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
  );
}