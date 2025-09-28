// screens/login_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart'; // ✅ NOUVEAU: Import AuthService
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ✅ MÉTHODE DE CONNEXION AMÉLIORÉE avec sauvegarde ID étudiant
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final hasConnection = await _checkInternetConnection();
    if (!hasConnection) {
      _showError('لا يوجد اتصال بالإنترنت. يرجى التحقق من الاتصال والمحاولة مرة أخرى');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ✅ UTILISER AuthService au lieu d'ApiService pour une gestion complète
      final result = await AuthService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        // ✅ NOUVEAU: Vérifier que l'ID étudiant est bien sauvegardé
        final studentId = await AuthService.getStudentId();
        final userData = result['data'];
        final userName = userData?['user']?['name'] ?? 'المستخدم';

        print('✅ تم تسجيل الدخول للمستخدم: $userName');
        print('👤 Student ID محفوظ: $studentId');
        print('🔐 Token محفوظ: ${userData?['token'] != null}');

        // ✅ NOUVEAU: Debug des informations sauvegardées
        await AuthService.debugInfo();

        _showSuccess('مرحباً $userName، تم تسجيل الدخول بنجاح');
        _passwordController.clear();

        // ✅ VÉRIFICATION: S'assurer que l'ID étudiant est présent
        if (studentId == null) {
          print('⚠️ [LoginScreen] Student ID manquant après connexion');
          _showError('خطأ في حفظ بيانات المستخدم. يرجى المحاولة مرة أخرى');
          return;
        }

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }

      } else {
        // Gestion des erreurs de connexion
        String errorMessage = result['message'] ?? 'خطأ في البيانات. يرجى المحاولة مرة أخرى';

        // Messages d'erreur personnalisés
        if (errorMessage.contains('password') || errorMessage.contains('كلمة المرور')) {
          errorMessage = 'كلمة المرور غير صحيحة';
        } else if (errorMessage.contains('email') || errorMessage.contains('البريد')) {
          errorMessage = 'البريد الإلكتروني غير مسجل';
        } else if (errorMessage.contains('credentials') || errorMessage.contains('بيانات')) {
          errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        }

        _showError(errorMessage);

        // Debug des erreurs
        final errors = result['errors'] as Map<String, dynamic>?;
        if (errors != null) {
          errors.forEach((field, messages) {
            print('❌ خطأ في الحقل $field: $messages');
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('خطأ في الاتصال. تحقق من الإنترنت وحاول مرة أخرى');
      print('❌ خطأ في تسجيل الدخول: $e');
    }
  }

  // ✅ NOUVEAU: Test de connexion avec affichage des informations
  Future<void> _testLogin() async {
    print('\n🧪 [LoginScreen] === TEST DE CONNEXION ===');

    // Test de l'authentification
    final isAuth = await AuthService.isAuthenticated();
    print('🔐 Authentifié: $isAuth');

    if (isAuth) {
      final studentId = await AuthService.getStudentId();
      final studentInfo = await AuthService.getStudentInfo();

      print('👤 Student ID: $studentId');
      print('📋 Student Info: $studentInfo');

      // Test des API formations
      print('\n🧪 Test des APIs...');
      // Vous pouvez décommenter ces lignes pour tester
      // await FormationService.testAllEndpoints();
    }

    print('=== FIN TEST DE CONNEXION ===\n');
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'إخفاء',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        backgroundColor: AppTheme.darkGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'إخفاء',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  Future<bool> _checkInternetConnection() async {
    try {
      return await ApiService.checkConnection();
    } catch (e) {
      return false;
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _navigateToRegister() {
    Navigator.pushNamed(context, '/register');
  }

  void _navigateToForgotPassword() {
    _showError('ميزة استعادة كلمة المرور ستكون متاحة قريباً');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: const Text('تسجيل الدخول'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.darkGray,
        // ✅ NOUVEAU: Bouton de test en mode debug
        actions: [
          if (const bool.fromEnvironment('dart.vm.product') == false)
            IconButton(
              icon: const Icon(Icons.bug_report),
              onPressed: _testLogin,
              tooltip: 'Test de connexion',
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Logo/Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBlue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: 60,
                    color: AppTheme.darkBlue,
                  ),
                ),

                const SizedBox(height: 48),

                // Formulaire de connexion
                Card(
                  elevation: 8,
                  shadowColor: AppTheme.darkGray.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Champ email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال البريد الإلكتروني';
                            }
                            if (!_isValidEmail(value.trim())) {
                              return 'تنسيق البريد الإلكتروني غير صحيح';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'البريد الإلكتروني',
                            hintText: 'example@email.com',
                            prefixIcon: Icon(Icons.email_outlined, color: AppTheme.khakiBrown),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.darkBlue, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Champ mot de passe
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال كلمة المرور';
                            }
                            if (value.length < 6) {
                              return 'كلمة المرور يجب أن تكون على الأقل 6 أحرف';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
                            prefixIcon: Icon(Icons.lock_outline, color: AppTheme.khakiBrown),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: AppTheme.darkGray,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.darkBlue, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Bouton de connexion
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.darkBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : const Text(
                              'دخول',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Lien mot de passe oublié
                        TextButton(
                          onPressed: _isLoading ? null : _navigateToForgotPassword,
                          child: Text(
                            'نسيت كلمة المرور؟',
                            style: TextStyle(
                              color: AppTheme.khakiBrown,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Lien vers l'inscription
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'لا تملك حساباً؟ ',
                      style: TextStyle(
                        color: AppTheme.darkGray,
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isLoading ? null : _navigateToRegister,
                      child: Text(
                        'إنشاء حساب جديد',
                        style: TextStyle(
                          color: AppTheme.darkBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ✅ NOUVEAU: Zone de debug (visible uniquement en mode développement)
                if (const bool.fromEnvironment('dart.vm.product') == false)
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'MODE DÉVELOPPEMENT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                final studentId = await AuthService.getStudentId();
                                _showSuccess('Student ID: ${studentId ?? 'Non trouvé'}');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                minimumSize: const Size(100, 30),
                              ),
                              child: const Text('ID', style: TextStyle(fontSize: 12)),
                            ),
                            ElevatedButton(
                              onPressed: () => AuthService.debugInfo(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                minimumSize: const Size(100, 30),
                              ),
                              child: const Text('Debug', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}