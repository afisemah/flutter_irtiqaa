import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/formation_models.dart';
import '../providers/formation_provider.dart';
import 'registration_screen.dart';

class FormationDetailsScreen extends StatefulWidget {
  final dynamic formation;
  final FormationType formationType;

  const FormationDetailsScreen({
    Key? key,
    required this.formation,
    required this.formationType,
  }) : super(key: key);

  @override
  State<FormationDetailsScreen> createState() => _FormationDetailsScreenState();
}

class _FormationDetailsScreenState extends State<FormationDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  dynamic _detailedFormation;
  dynamic _registration;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _loadFormationDetails();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadFormationDetails() async {
    setState(() => _isLoading = true);

    final provider = context.read<FormationProvider>();

    try {
      // Charger les détails selon le type
      switch (widget.formationType) {
        case FormationType.batch:
          _detailedFormation = await provider.getBatchDetails(widget.formation.batchId);
          break;
        case FormationType.session:
          _detailedFormation = await provider.getSessionDetails(widget.formation.sessionId);
          break;
        case FormationType.individual:
          _detailedFormation = await provider.getIndividualTrainingDetails(widget.formation.individualId);
          break;
      }

      // Charger les détails d'inscription si l'utilisateur est inscrit
      if (_isRegistered(_detailedFormation ?? widget.formation)) {
        _registration = await provider.getRegistrationDetails(
          _getFormationId(_detailedFormation ?? widget.formation),
          widget.formationType,
        );
      }
    } catch (e) {
      _detailedFormation = widget.formation;
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final formation = _detailedFormation ?? widget.formation;
    final isRegistered = _isRegistered(formation);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getFormationName(formation)),
        backgroundColor: _getTypeColor(),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFormationDetails,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          onRefresh: _loadFormationDetails,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                if (isRegistered && _registration != null)
                  _buildRegisteredView(formation, _registration)
                else
                  _buildGuestView(formation),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(formation, isRegistered),
    );
  }

  // ============================================
  // VUE POUR LES UTILISATEURS INSCRITS
  // ============================================

  Widget _buildRegisteredView(dynamic formation, dynamic registration) {
    return Column(
      children: [
        _buildRegisteredHeader(formation, registration),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildRegistrationInfo(registration),
              const SizedBox(height: 16),
              if (registration.registrationStatus == 'approved' ||
                  registration.registrationStatus == 'completed')
                _buildProgressCard(registration),
              const SizedBox(height: 16),
              _buildActionsCard(registration, formation),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegisteredHeader(dynamic formation, dynamic registration) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _getStatusColor(registration.registrationStatus),
            _getStatusColor(registration.registrationStatus).withOpacity(0.8),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.formationType.displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getFormationName(formation),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.school, color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _getProgramName(formation),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(_getFormationTypeIcon(), color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Text(
                  _getFormationTypeLabel(),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _getStatusText(registration.registrationStatus),
                    style: TextStyle(
                      color: _getStatusColor(registration.registrationStatus),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  'رقم التسجيل: #${registration.registrationId}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationInfo(dynamic registration) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: _getTypeColor()),
                const SizedBox(width: 8),
                const Text(
                  'معلومات التسجيل',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'تاريخ التسجيل',
              _formatDateTime(registration.registrationDate),
              Icons.calendar_today,
              Colors.green,
            ),
            _buildInfoRow(
              'اسم الطالب',
              registration.studentName ?? 'غير محدد',
              Icons.person,
              Colors.blue,
            ),
            if (registration.startDate != null)
              _buildInfoRow(
                'تاريخ البدء',
                _formatDate(registration.startDate),
                Icons.play_circle_outline,
                Colors.green,
              ),
            if (registration.endDate != null)
              _buildInfoRow(
                'تاريخ الانتهاء',
                _formatDate(registration.endDate),
                Icons.stop_circle_outlined,
                Colors.red,
              ),
            if (registration.notes != null && registration.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.sticky_note_2, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        registration.notes,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(dynamic registration) {
    final progress = registration.progress ?? 0.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[400]!, Colors.teal[400]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.trending_up, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'التقدم في التدريب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: progress / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  Text(
                    '${progress.toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _getProgressText(progress),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionsCard(dynamic registration, dynamic formation) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: _getTypeColor()),
                const SizedBox(width: 8),
                const Text(
                  'الإجراءات المتاحة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (registration.registrationStatus == 'approved')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/today');
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('دخول التدريب'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showUnregisterDialog(registration),
                icon: const Icon(Icons.cancel),
                label: const Text('إلغاء التسجيل'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/my-registrations');
                },
                icon: const Icon(Icons.list),
                label: const Text('جميع تسجيلاتي'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // VUE POUR LES VISITEURS NON INSCRITS
  // ============================================

  Widget _buildGuestView(dynamic formation) {
    return Column(
      children: [
        _buildGuestHeader(formation),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (formation.description != null)
                _buildDescriptionCard(formation.description),
              const SizedBox(height: 16),
              _buildFormationInfo(formation),
              if (widget.formationType == FormationType.individual)
                const SizedBox(height: 16),
              if (widget.formationType == FormationType.individual)
                _buildIndividualInfo(formation),
              const SizedBox(height: 16),
              _buildRegistrationCard(formation),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGuestHeader(dynamic formation) {
    final canRegister = formation.isRegistrationOpen && formation.isActive;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_getTypeColor(), _getTypeColor().withOpacity(0.8)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.formationType.displayName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _getFormationName(formation),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.school, color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _getProgramName(formation),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(_getFormationTypeIcon(), color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Text(
                  _getFormationTypeLabel(),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    canRegister ? 'متاح للتسجيل' : 'غير متاح',
                    style: TextStyle(
                      color: canRegister ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (widget.formationType == FormationType.batch &&
                    formation.skipAcceptance != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: formation.skipAcceptance ? Colors.amber : Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          formation.skipAcceptance
                              ? Icons.fast_forward
                              : Icons.check_circle,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formation.skipAcceptance ? 'قبول مباشر' : 'قبول بعد التأكيد',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard(String description) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: _getTypeColor()),
                const SizedBox(width: 8),
                const Text(
                  'الوصف',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormationInfo(dynamic formation) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: _getTypeColor()),
                const SizedBox(width: 8),
                Text(
                  widget.formationType == FormationType.batch
                      ? 'تفاصيل الدفعة'
                      : widget.formationType == FormationType.session
                      ? 'تفاصيل الجلسة'
                      : 'تفاصيل التكوين',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'تاريخ بداية التسجيل',
              _formatDate(formation.startRegisterDate),
              Icons.calendar_today,
              Colors.green,
            ),
            _buildInfoRow(
              'تاريخ انتهاء التسجيل',
              _formatDate(formation.endRegisterDate),
              Icons.event_busy,
              Colors.red,
            ),
            _buildInfoRow(
              'تاريخ البداية',
              _formatDate(formation.startDate),
              Icons.play_circle_outline,
              Colors.green,
            ),
            if (formation.endDate != null && formation.endDate != '0000-00-00')
              _buildInfoRow(
                'تاريخ النهاية',
                _formatDate(formation.endDate),
                Icons.stop_circle_outlined,
                Colors.red,
              ),
            if (widget.formationType != FormationType.individual)
              _buildInfoRow(
                'المسجلون حالياً',
                '${formation.currentRegistrations} طالب',
                Icons.people,
                Colors.blue,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndividualInfo(dynamic formation) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_outline, color: _getTypeColor()),
                const SizedBox(width: 8),
                const Text(
                  'مميزات التكوين الفردي',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'نوع التكوين',
              'فردي ومخصص',
              Icons.star,
              Colors.purple,
            ),
            _buildInfoRow(
              'المرونة',
              'جدول مرن حسب الطالب',
              Icons.access_time,
              Colors.orange,
            ),
            _buildInfoRow(
              'المتابعة',
              'فردية ومكثفة',
              Icons.person_pin,
              Colors.blue,
            ),
            _buildInfoRow(
              'التخصيص',
              'خطة مخصصة لكل طالب',
              Icons.psychology,
              Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationCard(dynamic formation) {
    final canRegister = formation.isRegistrationOpen && formation.isActive;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_getTypeColor(), _getTypeColor().withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'التسجيل',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (canRegister) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToRegistration(formation),
                    icon: const Icon(Icons.how_to_reg),
                    label: const Text('سجل في التكوين'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _getTypeColor(),
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'التسجيل غير متاح حالياً',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.list),
                  label: Text(
                    widget.formationType == FormationType.batch
                        ? 'جميع الدفعات'
                        : widget.formationType == FormationType.session
                        ? 'جميع الجلسات'
                        : 'جميع التكوينات',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // WIDGETS COMMUNS
  // ============================================

  Widget _buildInfoRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(dynamic formation, bool isRegistered) {
    if (isRegistered) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          border: Border(top: BorderSide(color: Colors.grey[300]!)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text(
              'أنت مسجل في هذا التكوين',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ============================================
  // MÉTHODES UTILITAIRES
  // ============================================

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

  IconData _getFormationTypeIcon() {
    switch (widget.formationType) {
      case FormationType.batch:
        return Icons.people;
      case FormationType.session:
        return Icons.event_seat;
      case FormationType.individual:
        return Icons.person;
    }
  }

  String _getFormationTypeLabel() {
    switch (widget.formationType) {
      case FormationType.batch:
        return 'دفعة جماعية';
      case FormationType.session:
        return 'جلسة تدريبية';
      case FormationType.individual:
        return 'تكوين فردي';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'approved':
        return Colors.green;
      case 'completed':
        return Colors.teal;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'approved':
        return 'مقبول';
      case 'completed':
        return 'مكتمل';
      case 'rejected':
        return 'مرفوض';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }

  String _getProgressText(double progress) {
    if (progress == 0) return 'لم تبدأ بعد';
    if (progress < 25) return 'في البداية';
    if (progress < 50) return 'تقدم جيد';
    if (progress < 75) return 'تقدم ممتاز';
    if (progress < 100) return 'أوشكت على الانتهاء';
    return 'مكتمل!';
  }

  String _getFormationName(dynamic formation) {
    switch (widget.formationType) {
      case FormationType.batch:
        return formation.batchName ?? 'دفعة غير محددة';
      case FormationType.session:
        return formation.sessionName ?? 'جلسة غير محددة';
      case FormationType.individual:
        return formation.individualName ?? 'تكوين فردي غير محدد';
    }
  }

  String _getProgramName(dynamic formation) {
    return formation.program?.programName ?? 'برنامج غير محدد';
  }

  int _getFormationId(dynamic formation) {
    switch (widget.formationType) {
      case FormationType.batch:
        return formation.batchId;
      case FormationType.session:
        return formation.sessionId;
      case FormationType.individual:
        return formation.individualId;
    }
  }

  bool _isRegistered(dynamic formation) {
    final provider = context.read<FormationProvider>();
    switch (widget.formationType) {
      case FormationType.batch:
        return provider.isRegisteredToBatch(formation.batchId ?? 0);
      case FormationType.session:
        return provider.isRegisteredToSession(formation.sessionId ?? 0);
      case FormationType.individual:
        return provider.isRegisteredToIndividual(formation.individualId ?? 0);
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'غير محدد';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'غير محدد';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  void _navigateToRegistration(dynamic formation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RegistrationScreen(
          formationId: _getFormationId(formation),
          formationType: widget.formationType,
          formationName: _getFormationName(formation),
        ),
      ),
    );
  }

  void _showUnregisterDialog(dynamic registration) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('تأكيد الإلغاء'),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من إلغاء التسجيل في هذا التكوين؟',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final provider = context.read<FormationProvider>();
              final success = await provider.unregister(
                registration.registrationId,
                'طلب الطالب',
              );

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إلغاء التسجيل بنجاح'),
                    backgroundColor: Colors.green,
                  ),
                );
                // Recharger les détails
                _loadFormationDetails();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('فشل إلغاء التسجيل'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('تأكيد الإلغاء'),
          ),
        ],
      ),
    );
  }
}