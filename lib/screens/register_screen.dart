// screens/register_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Méthode d'inscription corrigée
  Future<void> _register() async {
    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // التحقق من الاتصال بالإنترنت أولاً
    final hasConnection = await _checkInternetConnection();
    if (!hasConnection) {
      _showError('لا يوجد اتصال بالإنترنت. يرجى التحقق من الاتصال والمحاولة مرة أخرى');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result != null && result['success'] == true) {
        // إنشاء الحساب بنجاح
        _showSuccess('تم إنشاء الحساب بنجاح. يرجى تسجيل الدخول');

        // مسح الحقول
        _nameController.clear();
        _emailController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();

        // الانتقال إلى صفحة تسجيل الدخول
        if (mounted) {
          Navigator.pop(context);
        }

      } else {
        // التعامل مع الأخطاء
        final errorMessage = result?['message'] ?? 'خطأ في إنشاء الحساب. يرجى المحاولة مرة أخرى';
        _showError(errorMessage);

        // عرض أخطاء التحقق من الصحة إن وجدت
        final errors = result?['errors'] as Map<String, dynamic>?;
        if (errors != null) {
          String detailedErrors = '';

          if (errors['name'] != null) {
            detailedErrors += 'خطأ في الاسم: ${_formatErrorMessage(errors['name'])}\n';
          }
          if (errors['email'] != null) {
            detailedErrors += 'خطأ في البريد الإلكتروني: ${_formatErrorMessage(errors['email'])}\n';
          }
          if (errors['password'] != null) {
            detailedErrors += 'خطأ في كلمة المرور: ${_formatErrorMessage(errors['password'])}\n';
          }

          if (detailedErrors.isNotEmpty) {
            _showError(detailedErrors.trim());
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('خطأ في الاتصال. تحقق من الإنترنت وحاول مرة أخرى');
      print('خطأ في التسجيل: $e');
    }
  }

  // تنسيق رسائل الخطأ من الخادم
  String _formatErrorMessage(dynamic errorData) {
    if (errorData is List) {
      return errorData.join(', ');
    } else if (errorData is String) {
      return errorData;
    }
    return errorData.toString();
  }

  // Méthodes مساعدة لعرض الرسائل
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

  // Méthode للتحقق من حالة الاتصال بالإنترنت
  Future<bool> _checkInternetConnection() async {
    try {
      return await ApiService.checkConnection();
    } catch (e) {
      return false;
    }
  }

  // Méthode للتحقق من صحة البريد الإلكتروني
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Méthode للتحقق من قوة كلمة المرور
  String? _validatePassword(String password) {
    if (password.length < 6) {
      return 'كلمة المرور يجب أن تكون على الأقل 6 أحرف';
    }
    if (!password.contains(RegExp(r'[A-Za-z]'))) {
      return 'كلمة المرور يجب أن تحتوي على حروف';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'كلمة المرور يجب أن تحتوي على أرقام';
    }
    return null; // كلمة المرور صحيحة
  }

  // Naviguer vers la page de connexion
  void _navigateToLogin() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.darkGray,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Logo/Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.darkGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_add_outlined,
                    size: 60,
                    color: AppTheme.darkGreen,
                  ),
                ),

                const SizedBox(height: 32),

                // Formulaire d'inscription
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
                        // Champ nom complet
                        TextFormField(
                          controller: _nameController,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال الاسم الكامل';
                            }
                            if (value.trim().length < 2) {
                              return 'الاسم يجب أن يكون على الأقل حرفين';
                            }
                            if (value.trim().split(' ').length < 2) {
                              return 'يرجى إدخال الاسم الأول والأخير';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'الاسم الكامل',
                            hintText: 'مثال: أحمد محمد',
                            prefixIcon: Icon(Icons.person_outline, color: AppTheme.khakiBrown),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.darkGreen, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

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
                              borderSide: BorderSide(color: AppTheme.darkGreen, width: 2),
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
                            return _validatePassword(value);
                          },
                          decoration: InputDecoration(
                            labelText: 'كلمة المرور',
                            hintText: 'على الأقل 6 أحرف تحتوي على أرقام وحروف',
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
                              borderSide: BorderSide(color: AppTheme.darkGreen, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Champ confirmation mot de passe
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى تأكيد كلمة المرور';
                            }
                            if (value != _passwordController.text) {
                              return 'كلمات المرور غير متطابقة';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'تأكيد كلمة المرور',
                            prefixIcon: Icon(Icons.lock_outline, color: AppTheme.khakiBrown),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                color: AppTheme.darkGray,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.darkGreen, width: 2),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Bouton d'inscription
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.darkGreen,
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
                              'إنشاء حساب',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // معلومات إضافية
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.darkGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppTheme.darkGreen,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'بإنشائك للحساب، فإنك توافق على شروط الخدمة وسياسة الخصوصية',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.darkGray,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Lien vers la connexion
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'تملك حساباً بالفعل؟ ',
                      style: TextStyle(
                        color: AppTheme.darkGray,
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isLoading ? null : _navigateToLogin,
                      child: Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          color: AppTheme.darkGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}