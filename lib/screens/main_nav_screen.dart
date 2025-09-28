// screens/main_nav_screen.dart
import 'package:flutter/material.dart';
import '../widgets/animated_nav_bar.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'formations_list_screen.dart';
import 'calendar_screen.dart';
import 'today_course_screen.dart';

class MainNavScreen extends StatefulWidget {
  @override
  _MainNavScreenState createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _fabAnimationController;

  final List<Widget> _screens = [
    DashboardScreen(),
    TodayCourseScreen(),
    FormationsListScreen(),
    CalendarScreen(),
    ProfileScreen(), // Placeholder pour le profil
  ];

  final List<NavBarItem> _navItems = [
    NavBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'الرئيسية',
    ),
    NavBarItem(
      icon: Icons.school_outlined,
      activeIcon: Icons.school,
      label: 'الدرس',
    ),
    NavBarItem(
      icon: Icons.list_alt_outlined,
      activeIcon: Icons.list_alt,
      label: 'الجلسات',
    ),
    NavBarItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
      label: 'التقويم',
    ),
    NavBarItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'الملف الشخصي',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _fabAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    _pageController.animateToPage(
      index,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    // Animation pour le FAB
    _fabAnimationController.reset();
    _fabAnimationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Contenu des pages
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: _screens,
          ),
          // Navigation Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedNavBar(
              currentIndex: _currentIndex,
              onTap: _onNavTap,
              items: _navItems,
              backgroundColor: Colors.white,
              selectedColor: AppTheme.darkBlue,
              unselectedColor: AppTheme.darkGray.withOpacity(0.6),
              height: 75,
            ),
          ),
        ],
      ),
    );
  }
}

// Widget placeholder pour le profil
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: Text('الملف الشخصي'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.darkBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                size: 80,
                color: AppTheme.darkBlue,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'أحمد محمد',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'طالب متميز',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.darkGray.withOpacity(0.7),
              ),
            ),
            SizedBox(height: 40),
            Card(
              margin: EdgeInsets.symmetric(horizontal: 20),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildProfileStat('الدورات المكتملة', '12', Icons.check_circle),
                    Divider(),
                    _buildProfileStat('النقاط المكتسبة', '1420', Icons.star),
                    Divider(),
                    _buildProfileStat('الساعات المكتملة', '85', Icons.access_time),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'الملف الشخصي قيد التطوير',
              style: TextStyle(
                color: AppTheme.darkGray.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStat(String title, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.darkBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.darkBlue, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.darkGray,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkBlue,
            ),
          ),
        ],
      ),
    );
  }
}