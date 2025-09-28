// screens/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ Import ajouté pour HapticFeedback
import 'login_screen.dart';
import 'register_screen.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatefulWidget {
  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Configuration des animations
    _fadeController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.elasticOut,
    ));

    // Démarrage des animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(Duration(milliseconds: 300));
    _fadeController.forward();

    await Future.delayed(Duration(milliseconds: 400));
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: size.height - MediaQuery.of(context).padding.top,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 64 : 24,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo et animation d'icône
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: _buildLogoSection(),
                      ),
                    ),

                    SizedBox(height: isTablet ? 64 : 48),

                    // Texte d'accueil avec animation
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildWelcomeText(isTablet),
                      ),
                    ),

                    SizedBox(height: isTablet ? 80 : 60),

                    // Boutons d'action avec animation
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildActionButtons(context, isTablet),
                      ),
                    ),

                    SizedBox(height: 32),

                    // Texte de pied avec animation
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: _buildFooterText(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        // Conteneur principal avec effet glassmorphism
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.school_rounded,
                size: 60,
                color: Colors.white,
              ),
            ),
          ),
        ),

        SizedBox(height: 16),

        // Nom de l'application avec style élégant
        Text(
          'أكاديمية المستقبل',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeText(bool isTablet) {
    return Column(
      children: [
        // Titre principal
        Text(
          'أهلاً وسهلاً بك',
          style: TextStyle(
            fontSize: isTablet ? 42 : 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 16),

        // Sous-titre avec effet de machine à écrire simulé
        AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Container(
              constraints: BoxConstraints(maxWidth: 350),
              child: Text(
                'منصة التعلم الإلكتروني المتقدمة\nتعلم بطريقة ذكية ومرنة مع أفضل المدربين',
                style: TextStyle(
                  fontSize: isTablet ? 20 : 18,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            );
          },
        ),

        SizedBox(height: 24),

        // Statistiques rapides
        _buildQuickStats(),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatItem('1000+', 'طالب', Icons.people_outline),
          Container(
            width: 1,
            height: 30,
            color: Colors.white.withOpacity(0.3),
            margin: EdgeInsets.symmetric(horizontal: 16),
          ),
          _buildStatItem('50+', 'دورة', Icons.book_outlined),
          Container(
            width: 1,
            height: 30,
            color: Colors.white.withOpacity(0.3),
            margin: EdgeInsets.symmetric(horizontal: 16),
          ),
          _buildStatItem('20+', 'مدرب', Icons.school_outlined),
        ],
      ),
    );
  }

  Widget _buildStatItem(String number, String label, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white.withOpacity(0.8),
          size: 20,
        ),
        SizedBox(height: 4),
        Text(
          number,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  // ✅ Version corrigée de _buildActionButtons
  Widget _buildActionButtons(BuildContext context, bool isTablet) {
    return Column(
      children: [
        // Bouton de connexion principal
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () => _navigateToLogin(context),
            icon: Icon(
              Icons.login_rounded,
              size: 20,
            ),
            label: Text(
              'تسجيل الدخول',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.darkBlue,
              elevation: 4,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        SizedBox(height: 16),

        // Bouton d'inscription secondaire
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () => _navigateToRegister(context),
            icon: Icon(
              Icons.person_add_rounded,
              size: 20,
            ),
            label: Text(
              'إنشاء حساب جديد',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),

        SizedBox(height: 24),

        // Ligne de séparation avec texte
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'أو',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          ],
        ),

        SizedBox(height: 24),

        // Bouton de navigation invité
        TextButton.icon(
          onPressed: () => _exploreAsGuest(context),
          icon: Icon(
            Icons.visibility_outlined,
            color: Colors.white.withOpacity(0.8),
            size: 18,
          ),
          label: Text(
            'استكشاف كضيف',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterText() {
    return Column(
      children: [
        Text(
          'ابدأ رحلتك التعليمية اليوم',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.security_rounded,
              color: Colors.white.withOpacity(0.6),
              size: 16,
            ),
            SizedBox(width: 6),
            Text(
              'آمن ومحمي',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
            SizedBox(width: 16),
            Icon(
              Icons.support_agent_rounded,
              color: Colors.white.withOpacity(0.6),
              size: 16,
            ),
            SizedBox(width: 6),
            Text(
              'دعم 24/7',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Méthodes de navigation avec animations
  void _navigateToLogin(BuildContext context) {
    HapticFeedback.lightImpact(); // Retour haptique
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToRegister(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => RegisterScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(-1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: Duration(milliseconds: 400),
      ),
    );
  }

  void _exploreAsGuest(BuildContext context) {
    HapticFeedback.selectionClick();

    // Afficher un dialog d'information
    showDialog(
      context: context,
      builder: (context) => _buildGuestDialog(),
    );
  }

  Widget _buildGuestDialog() {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.khakiBrown.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.info_outline,
              color: AppTheme.khakiBrown,
              size: 24,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'استكشاف كضيف',
            style: TextStyle(
              color: AppTheme.darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'يمكنك استكشاف المنصة كضيف مع وصول محدود إلى:',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.darkGray,
              height: 1.5,
            ),
          ),
          SizedBox(height: 12),
          _buildFeatureItem('عرض الدورات المتاحة', Icons.visibility_outlined),
          _buildFeatureItem('قراءة الوصف والمحتوى', Icons.description_outlined),
          _buildFeatureItem('تصفح المدربين', Icons.people_outline),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.star_outline,
                  color: AppTheme.darkGreen,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'للوصول الكامل وحفظ التقدم، يُنصح بإنشاء حساب',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.darkGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'إلغاء',
            style: TextStyle(color: AppTheme.khakiBrown),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            // Naviguer vers l'écran d'exploration invité
            _navigateToGuestMode();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.darkBlue,
          ),
          child: Text('متابعة'),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String text, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.darkBlue,
            size: 18,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.darkGray.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToGuestMode() {
    // Implémenter la navigation vers le mode invité
    // Ceci pourrait naviguer vers une version limitée du dashboard
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.visibility, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('تم الدخول في وضع الضيف'),
          ],
        ),
        backgroundColor: AppTheme.darkGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: Duration(seconds: 3),
        action: SnackBarAction(
          label: 'إنشاء حساب',
          textColor: Colors.white,
          onPressed: () => _navigateToRegister(context),
        ),
      ),
    );
  }
}

// Classe utilitaire pour les animations personnalisées (optionnel)
class WelcomeAnimations {
  static Animation<double> createFadeAnimation(
      AnimationController controller, {
        double begin = 0.0,
        double end = 1.0,
        Curve curve = Curves.easeInOut,
      }) {
    return Tween<double>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static Animation<Offset> createSlideAnimation(
      AnimationController controller, {
        Offset begin = const Offset(0, 0.3),
        Offset end = Offset.zero,
        Curve curve = Curves.easeOutCubic,
      }) {
    return Tween<Offset>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static Animation<double> createScaleAnimation(
      AnimationController controller, {
        double begin = 0.8,
        double end = 1.0,
        Curve curve = Curves.elasticOut,
      }) {
    return Tween<double>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }
}