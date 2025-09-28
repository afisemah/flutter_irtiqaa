import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/formation_models.dart';
import '../providers/formation_provider.dart';

class RegistrationScreen extends StatefulWidget {
  final int formationId;
  final FormationType formationType;
  final String formationName;

  const RegistrationScreen({
    Key? key,
    required this.formationId,
    required this.formationType,
    required this.formationName,
  }) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _learningGoalsController = TextEditingController();
  final _availabilityController = TextEditingController();

  String _experienceLevel = 'beginner';
  String _learningPace = 'normal';
  String _communicationPreference = 'both';
  List<String> _preferredDays = [];
  String _preferredSchedule = '';

  bool _isLoading = false;

  final List<String> _weekDays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  void dispose() {
    _notesController.dispose();
    _learningGoalsController.dispose();
    _availabilityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل في التكوين'),
        backgroundColor: _getTypeColor(),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormationHeader(),
                    const SizedBox(height: 24),
                    _buildBasicInformation(),
                    const SizedBox(height: 24),
                    if (widget.formationType == FormationType.individual) ...[
                      _buildIndividualPreferences(),
                      const SizedBox(height: 24),
                    ],
                    _buildAdditionalInformation(),
                  ],
                ),
              ),
            ),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormationHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    widget.formationType.displayName,
                    style: TextStyle(
                      color: _getTypeColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.formationName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'يرجى ملء النموذج أدناه لإكمال عملية التسجيل',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInformation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المعلومات الأساسية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _learningGoalsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'أهدافك من التكوين',
                hintText: 'اذكر ما تريد تحقيقه من هذا التكوين...',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'يرجى ذكر أهدافك من التكوين';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _experienceLevel,
              decoration: const InputDecoration(
                labelText: 'مستوى الخبرة',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'beginner', child: Text('مبتدئ')),
                DropdownMenuItem(value: 'intermediate', child: Text('متوسط')),
                DropdownMenuItem(value: 'advanced', child: Text('متقدم')),
              ],
              onChanged: (value) {
                setState(() {
                  _experienceLevel = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _learningPace,
              decoration: const InputDecoration(
                labelText: 'وتيرة التعلم المفضلة',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'slow', child: Text('بطيئة')),
                DropdownMenuItem(value: 'normal', child: Text('عادية')),
                DropdownMenuItem(value: 'fast', child: Text('سريعة')),
              ],
              onChanged: (value) {
                setState(() {
                  _learningPace = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndividualPreferences() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تفضيلات التكوين الفردي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'الأيام المفضلة للتدريب:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _weekDays.map((day) {
                final isSelected = _preferredDays.contains(day);
                return FilterChip(
                  label: Text(day),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _preferredDays.add(day);
                      } else {
                        _preferredDays.remove(day);
                      }
                    });
                  },
                  selectedColor: _getTypeColor().withOpacity(0.2),
                  checkmarkColor: _getTypeColor(),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _availabilityController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'الأوقات المتاحة',
                hintText: 'مثال: من 9 صباحاً إلى 12 ظهراً، أو مساءً بعد 6',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _communicationPreference,
              decoration: const InputDecoration(
                labelText: 'تفضيل التواصل',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'video', child: Text('مكالمات فيديو فقط')),
                DropdownMenuItem(value: 'audio', child: Text('مكالمات صوتية فقط')),
                DropdownMenuItem(value: 'both', child: Text('كلاهما')),
                DropdownMenuItem(value: 'in_person', child: Text('وجهاً لوجه')),
              ],
              onChanged: (value) {
                setState(() {
                  _communicationPreference = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _preferredSchedule,
              decoration: const InputDecoration(
                labelText: 'الجدول الزمني المفضل',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: '', child: Text('اختر الجدول المفضل')),
                DropdownMenuItem(value: 'morning', child: Text('صباحي (8-12)')),
                DropdownMenuItem(value: 'afternoon', child: Text('بعد الظهر (12-17)')),
                DropdownMenuItem(value: 'evening', child: Text('مسائي (17-21)')),
                DropdownMenuItem(value: 'flexible', child: Text('مرن')),
              ],
              onChanged: (value) {
                setState(() {
                  _preferredSchedule = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInformation() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات إضافية',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'ملاحظات إضافية (اختياري)',
                hintText: 'أي معلومات أخرى تريد مشاركتها مع المدرب...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'معلومات مهمة',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• سيتم التواصل معك خلال 24 ساعة لتأكيد التسجيل\n'
                        '• يمكنك تعديل تفضيلاتك لاحقاً عبر الملف الشخصي\n'
                        '• جميع المعلومات الشخصية محمية وسرية',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Consumer<FormationProvider>(
            builder: (context, provider, child) {
              if (provider.error != null) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitRegistration,
              style: ElevatedButton.styleFrom(
                backgroundColor: _getTypeColor(),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text(
                'تأكيد التسجيل',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor() {
    switch (widget.formationType) {
      case FormationType.batch:
        return Colors.blue;
      case FormationType.session:
        return Colors.orange;
      case FormationType.individual:
        return Colors.purple;
    }
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validation spécifique pour les formations individuelles
    if (widget.formationType == FormationType.individual) {
      if (_preferredDays.isEmpty) {
        _showErrorDialog('يرجى اختيار يوم واحد على الأقل للتدريب');
        return;
      }
    }

    setState(() => _isLoading = true);

    final registrationRequest = RegistrationRequest(
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      preferredSchedule: _preferredSchedule.isEmpty ? null : _preferredSchedule,
      learningGoals: _learningGoalsController.text.trim(),
      experienceLevel: _experienceLevel,
      availability: _availabilityController.text.trim().isEmpty ? null : _availabilityController.text.trim(),
      preferredDays: _preferredDays.isEmpty ? null : _preferredDays,
      learningPace: _learningPace,
      communicationPreference: _communicationPreference,
    );

    final provider = context.read<FormationProvider>();
    bool success = false;

    try {
      switch (widget.formationType) {
        case FormationType.batch:
          success = await provider.registerToBatch(widget.formationId, registrationRequest);
          break;
        case FormationType.session:
          success = await provider.registerToSession(widget.formationId, registrationRequest);
          break;
        case FormationType.individual:
          success = await provider.registerToIndividualTraining(widget.formationId, registrationRequest);
          break;
      }

      if (success) {
        _showSuccessDialog();
      }
    } catch (e) {
      _showErrorDialog('حدث خطأ غير متوقع: ${e.toString()}');
    }

    setState(() => _isLoading = false);
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('تم التسجيل بنجاح'),
          ],
        ),
        content: const Text(
          'تم تسجيلك في التكوين بنجاح. سيتم التواصل معك قريباً لتأكيد التفاصيل.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // إغلاق الحوار
              Navigator.of(context).pop(); // العودة للشاشة السابقة
            },
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('خطأ'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }
}