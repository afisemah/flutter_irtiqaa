// screens/dashboard_screen.dart (version mise à jour)
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'today_course_screen.dart';
//import 'sessions_list_screen.dart';
import 'formations_list_screen.dart';
import 'calendar_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? dashboardData;
  bool _isLoading = true;
  String userName = '';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _loadUserName();
  }

  Future<void> _loadDashboardData() async {
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      dashboardData = {
        'completedCourses': 12,
        'ongoingCourses': 3,
        'totalHours': 85,
        'totalPoints': 1420,
        'todayTasks': 4,
        'upcomingSessions': 2,
      };
      _isLoading = false;
    });
  }

  Future<void> _loadUserName() async {
    setState(() {
      userName = 'أحمد محمد';
    });
  }

  Widget _buildWelcomeHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.surfaceGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBlue.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.waving_hand,
                  color: AppTheme.darkBlue,
                  size: 24,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً $userName',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: AppTheme.darkBlue,
                        fontSize: 22,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'إليك ملخص نشاطك اليوم',
                      style: TextStyle(
                        color: AppTheme.darkGray.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              // Notifications et profil déplacés ici
              Row(
                children: [
                  IconButton(
                    icon: Stack(
                      children: [
                        Icon(Icons.notifications_outlined, color: AppTheme.darkGray),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '3',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('لديك 3 إشعارات جديدة'),
                          backgroundColor: AppTheme.darkBlue,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.darkGray.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayTasksCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today_outlined, color: AppTheme.khakiBrown, size: 24),
                SizedBox(width: 12),
                Text(
                  'مهام اليوم',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBlue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildTaskItem('إكمال درس البرمجة', Icons.code, false),
            _buildTaskItem('مراجعة الواجب', Icons.assignment, true),
            _buildTaskItem('حضور الجلسة المسائية', Icons.video_call, false),
            _buildTaskItem('قراءة المقال الأسبوعي', Icons.article, false),
            SizedBox(height: 12),
            LinearProgressIndicator(
              value: 0.25,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.darkGreen),
            ),
            SizedBox(height: 8),
            Text(
              'مكتمل: 1 من 4 مهام',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.darkGray.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(String title, IconData icon, bool isCompleted) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? AppTheme.darkGreen : Colors.grey[400],
            size: 20,
          ),
          SizedBox(width: 12),
          Icon(icon, size: 16, color: AppTheme.darkGray.withOpacity(0.6)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: isCompleted
                    ? AppTheme.darkGray.withOpacity(0.6)
                    : AppTheme.darkGray,
                decoration: isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: AppTheme.nightBlue, size: 24),
                SizedBox(width: 12),
                Text(
                  'النشاط الأخير',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBlue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildActivityItem(
              'اكتمل درس "مقدمة في Flutter"',
              '2 ساعات',
              Icons.check_circle,
              AppTheme.darkGreen,
            ),
            _buildActivityItem(
              'تم التسجيل في "ورشة التصميم"',
              '5 ساعات',
              Icons.event,
              AppTheme.khakiBrown,
            ),
            _buildActivityItem(
              'حصلت على 50 نقطة',
              '1 يوم',
              Icons.star,
              AppTheme.nightBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.darkGray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.darkGray.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToTodayCourse() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TodayCourseScreen()),
    );
  }

  void _navigateToSessionsList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormationsListScreen()),
    );
  }

  void _navigateToCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CalendarScreen()),
    );
  }

  void _navigateToInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('صفحة المعلومات قيد التطوير'),
        backgroundColor: AppTheme.khakiBrown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: AppTheme.darkBlue))
            : RefreshIndicator(
          onRefresh: _loadDashboardData,
          color: AppTheme.darkBlue,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 100), // Bottom padding pour la nav bar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Header
                _buildWelcomeHeader(),
                SizedBox(height: 24),

                // Statistics Cards
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.3,
                  children: [
                    _buildStatCard(
                      'الدورات المكتملة',
                      dashboardData?['completedCourses']?.toString() ?? '0',
                      Icons.check_circle_outline,
                      AppTheme.darkGreen,
                    ),
                    _buildStatCard(
                      'الدورات الجارية',
                      dashboardData?['ongoingCourses']?.toString() ?? '0',
                      Icons.play_circle_outline,
                      AppTheme.darkBlue,
                    ),
                    _buildStatCard(
                      'الساعات المكتملة',
                      dashboardData?['totalHours']?.toString() ?? '0',
                      Icons.access_time,
                      AppTheme.khakiBrown,
                    ),
                    _buildStatCard(
                      'النقاط المكتسبة',
                      dashboardData?['totalPoints']?.toString() ?? '0',
                      Icons.star_outline,
                      AppTheme.nightBlue,
                    ),
                  ],
                ),

                SizedBox(height: 32),
                Text(
                  'الإجراءات السريعة',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 20,
                    color: AppTheme.darkBlue,
                  ),
                ),
                SizedBox(height: 16),

                // Quick Actions
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildQuickActionCard(
                      'درس اليوم',
                      Icons.today_outlined,
                      AppTheme.darkBlue,
                      _navigateToTodayCourse,
                    ),
                    _buildQuickActionCard(
                      'الجلسات المتاحة',
                      Icons.list_alt_outlined,
                      AppTheme.darkGreen,
                      _navigateToSessionsList,
                    ),
                    _buildQuickActionCard(
                      'التقويم',
                      Icons.calendar_month_outlined,
                      AppTheme.khakiBrown,
                      _navigateToCalendar,
                    ),
                    _buildQuickActionCard(
                      'معلومات أخرى',
                      Icons.info_outline,
                      AppTheme.nightBlue,
                      _navigateToInfo,
                    ),
                  ],
                ),

                SizedBox(height: 32),

                // Today's Tasks
                _buildTodayTasksCard(),

                SizedBox(height: 20),

                // Recent Activity
                _buildRecentActivityCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}