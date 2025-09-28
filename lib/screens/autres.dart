// screens/sessions_list_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class SessionsListScreen extends StatefulWidget {
  @override
  _SessionsListScreenState createState() => _SessionsListScreenState();
}

class _SessionsListScreenState extends State<SessionsListScreen> with TickerProviderStateMixin {
  List<dynamic>? sessions;
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'الكل';
  String _selectedLevel = 'الكل';
  late TabController _tabController;

  final List<String> categories = ['الكل', 'البرمجة', 'التصميم', 'التسويق', 'الأعمال', 'اللغات'];
  final List<String> levels = ['الكل', 'مبتدئ', 'متوسط', 'متقدم'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSessions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSessions() async {
    // Simulate API call with sample data
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      sessions = [
        {
          'id': '1',
          'title': 'ورشة تطوير تطبيقات Flutter المتقدمة',
          'description': 'تعلم تقنيات متقدمة في Flutter لبناء تطبيقات احترافية مع أفضل الممارسات في الصناعة.',
          'instructor': 'م. سارة أحمد',
          'instructorImage': null,
          'date': '2024-09-25',
          'time': '19:00',
          'duration': 120,
          'enrolledCount': 35,
          'maxCapacity': 50,
          'price': 150.0,
          'category': 'البرمجة',
          'level': 'متقدم',
          'rating': 4.9,
          'isEnrolled': false,
          'isFeatured': true,
          'tags': ['Flutter', 'Mobile', 'Advanced'],
        },
        {
          'id': '2',
          'title': 'أساسيات تصميم واجهات المستخدم',
          'description': 'مقدمة شاملة لتصميم واجهات المستخدم الحديثة وتجربة المستخدم الفعالة.',
          'instructor': 'د. محمد علي',
          'instructorImage': null,
          'date': '2024-09-22',
          'time': '16:30',
          'duration': 90,
          'enrolledCount': 42,
          'maxCapacity': 60,
          'price': 100.0,
          'category': 'التصميم',
          'level': 'مبتدئ',
          'rating': 4.7,
          'isEnrolled': true,
          'isFeatured': false,
          'tags': ['UI/UX', 'Design', 'Figma'],
        },
        {
          'id': '3',
          'title': 'استراتيجيات التسويق الرقمي',
          'description': 'تعلم أحدث استراتيجيات التسويق الرقمي وكيفية تطبيقها بفعالية.',
          'instructor': 'أ. فاطمة حسن',
          'instructorImage': null,
          'date': '2024-09-28',
          'time': '20:00',
          'duration': 105,
          'enrolledCount': 50,
          'maxCapacity': 50,
          'price': 120.0,
          'category': 'التسويق',
          'level': 'متوسط',
          'rating': 4.8,
          'isEnrolled': false,
          'isFeatured': true,
          'tags': ['Marketing', 'Digital', 'Social Media'],
        },
        {
          'id': '4',
          'title': 'إدارة المشاريع الذكية',
          'description': 'تطوير مهارات إدارة المشاريع باستخدام أدوات وتقنيات حديثة.',
          'instructor': 'م. أحمد خالد',
          'instructorImage': null,
          'date': '2024-09-30',
          'time': '18:00',
          'duration': 150,
          'enrolledCount': 28,
          'maxCapacity': 40,
          'price': 180.0,
          'category': 'الأعمال',
          'level': 'متوسط',
          'rating': 4.6,
          'isEnrolled': false,
          'isFeatured': false,
          'tags': ['Management', 'Agile', 'Leadership'],
        },
      ];
      _isLoading = false;
    });
  }

  Future<void> _enrollInSession(String sessionId) async {
    final success = await ApiService.enrollInSession(sessionId);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم التسجيل في الجلسة بنجاح'),
          backgroundColor: AppTheme.darkGreen,
        ),
      );
      _loadSessions(); // Reload to update status
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في التسجيل. يرجى المحاولة مرة أخرى'),
          backgroundColor: Colors.red[700],
        ),
      );
    }
  }

  List<dynamic> get filteredSessions {
    if (sessions == null) return [];

    return sessions!.where((session) {
      final title = session['title']?.toString().toLowerCase() ?? '';
      final instructor = session['instructor']?.toString().toLowerCase() ?? '';
      final category = session['category']?.toString() ?? '';
      final level = session['level']?.toString() ?? '';
      final query = _searchQuery.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          title.contains(query) ||
          instructor.contains(query);

      final matchesCategory = _selectedCategory == 'الكل' ||
          category == _selectedCategory;

      final matchesLevel = _selectedLevel == 'الكل' ||
          level == _selectedLevel;

      return matchesSearch && matchesCategory && matchesLevel;
    }).toList();
  }

  List<dynamic> get featuredSessions {
    return filteredSessions.where((session) => session['isFeatured'] == true).toList();
  }

  List<dynamic> get enrolledSessions {
    return filteredSessions.where((session) => session['isEnrolled'] == true).toList();
  }

  Widget _buildSearchAndFilters() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Search Bar
            TextField(
              textAlign: TextAlign.right,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'البحث في الجلسات والدورات...',
                prefixIcon: Icon(Icons.search, color: AppTheme.khakiBrown),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppTheme.smokeyWhite,
              ),
            ),
            SizedBox(height: 16),

            // Filters
            Row(
              children: [
                Expanded(
                  child: _buildFilterDropdown(
                    'التصنيف',
                    _selectedCategory,
                    categories,
                        (value) => setState(() => _selectedCategory = value!),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildFilterDropdown(
                    'المستوى',
                    _selectedLevel,
                    levels,
                        (value) => setState(() => _selectedLevel = value!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGray,
          ),
        ),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppTheme.smokeyWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: SizedBox(),
            onChanged: onChanged,
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final isEnrolled = session['isEnrolled'] ?? false;
    final isFull = session['enrolledCount'] >= session['maxCapacity'];
    final isFeatured = session['isFeatured'] ?? false;

    return Card(
      elevation: isFeatured ? 6 : 3,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isFeatured
            ? BorderSide(color: AppTheme.khakiBrown.withOpacity(0.3), width: 2)
            : BorderSide.none,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with badges
          if (isFeatured)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.khakiBrown.withOpacity(0.1), AppTheme.khakiBrown.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(Icons.star, color: AppTheme.khakiBrown, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'مميزة',
                    style: TextStyle(
                      color: AppTheme.khakiBrown,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getStatusColor(isEnrolled, isFull).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(isEnrolled, isFull),
                      style: TextStyle(
                        fontSize: 10,
                        color: _getStatusColor(isEnrolled, isFull),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Content
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Rating
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        session['title'] ?? '',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBlue,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 14),
                          SizedBox(width: 2),
                          Text(
                            '${session['rating']}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.amber[800],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Description
                Text(
                  session['description'] ?? '',
                  style: TextStyle(
                    color: AppTheme.darkGray.withOpacity(0.8),
                    height: 1.5,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 16),

                // Instructor and Category
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 16, color: AppTheme.darkGray.withOpacity(0.6)),
                    SizedBox(width: 4),
                    Text(
                      session['instructor'] ?? '',
                      style: TextStyle(
                        color: AppTheme.darkGray.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(session['category']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        session['category'] ?? '',
                        style: TextStyle(
                          fontSize: 10,
                          color: _getCategoryColor(session['category']),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 12),

                // Date, Time, Duration
                Row(
                  children: [
                    _buildInfoItem(Icons.calendar_today_outlined, session['date']),
                    SizedBox(width: 16),
                    _buildInfoItem(Icons.access_time, session['time']),
                    SizedBox(width: 16),
                    _buildInfoItem(Icons.timer_outlined, '${session['duration']} د'),
                  ],
                ),

                SizedBox(height: 12),

                // Enrollment info and Price
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 16, color: AppTheme.darkGray.withOpacity(0.6)),
                    SizedBox(width: 4),
                    Text(
                      '${session['enrolledCount']}/${session['maxCapacity']}',
                      style: TextStyle(
                        color: AppTheme.darkGray.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                    Spacer(),
                    if (session['price'] > 0)
                      Text(
                        '${session['price']} ريال',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGreen,
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.darkGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'مجاني',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 16),

                // Tags
                if (session['tags'] != null && session['tags'].isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: (session['tags'] as List).map<Widget>((tag) {
                      return Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.nightBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.nightBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                SizedBox(height: 16),

                // Progress bar for enrolled sessions
                if (isEnrolled) ...[
                  LinearProgressIndicator(
                    value: 0.3, // This would come from API
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.darkGreen),
                    minHeight: 4,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'التقدم: 30%',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.darkGray.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 12),
                ],

                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (isEnrolled || isFull)
                        ? null
                        : () => _enrollInSession(session['id']),
                    icon: Icon(
                      isEnrolled
                          ? Icons.play_arrow
                          : isFull
                          ? Icons.block
                          : Icons.add,
                      size: 18,
                    ),
                    label: Text(
                      isEnrolled
                          ? 'متابعة التعلم'
                          : isFull
                          ? 'الجلسة مكتملة'
                          : 'التسجيل في الجلسة',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isEnrolled
                          ? AppTheme.darkGreen
                          : isFull
                          ? Colors.grey[400]
                          : AppTheme.darkBlue,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.darkGray.withOpacity(0.6)),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: AppTheme.darkGray.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(bool isEnrolled, bool isFull) {
    if (isEnrolled) return AppTheme.darkGreen;
    if (isFull) return Colors.red[700]!;
    return AppTheme.darkBlue;
  }

  String _getStatusText(bool isEnrolled, bool isFull) {
    if (isEnrolled) return 'مسجل';
    if (isFull) return 'مكتملة';
    return 'متاحة';
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case 'البرمجة': return AppTheme.darkBlue;
      case 'التصميم': return AppTheme.khakiBrown;
      case 'التسويق': return AppTheme.darkGreen;
      case 'الأعمال': return AppTheme.nightBlue;
      default: return AppTheme.darkGray;
    }
  }

  Widget _buildTabContent(List<dynamic> sessionsList, String emptyMessage) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.darkBlue));
    }

    if (sessionsList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.khakiBrown.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.event_busy_outlined,
                size: 60,
                color: AppTheme.khakiBrown,
              ),
            ),
            SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(
                fontSize: 18,
                color: AppTheme.darkGray.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSessions,
      color: AppTheme.darkBlue,
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: sessionsList.length,
        itemBuilder: (context, index) {
          return _buildSessionCard(sessionsList[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: Text('الجلسات والدورات'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              _showFilterBottomSheet();
            },
          ),
          IconButton(
            icon: Icon(Icons.sort),
            onPressed: () {
              _showSortBottomSheet();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: Container(
            color: AppTheme.darkBlue,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: [
                Tab(text: 'الكل'),
                Tab(text: 'المميزة'),
                Tab(text: 'دوراتي'),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search and Filters
          Padding(
            padding: EdgeInsets.all(16),
            child: _buildSearchAndFilters(),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabContent(filteredSessions, 'لا توجد جلسات متاحة'),
                _buildTabContent(featuredSessions, 'لا توجد جلسات مميزة'),
                _buildTabContent(enrolledSessions, 'لم تسجل في أي دورة بعد'),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showCreateRequestDialog();
        },
        backgroundColor: AppTheme.khakiBrown,
        icon: Icon(Icons.add),
        label: Text('طلب دورة'),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تصفية الجلسات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBlue,
                ),
              ),
              SizedBox(height: 20),
              Text('نوع الدورة'),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['مجانية', 'مدفوعة', 'قريباً'].map((type) {
                  return FilterChip(
                    label: Text(type),
                    selected: false,
                    onSelected: (selected) {},
                    selectedColor: AppTheme.darkBlue.withOpacity(0.2),
                    checkmarkColor: AppTheme.darkBlue,
                  );
                }).toList(),
              ),
              SizedBox(height: 16),
              Text('التوقيت'),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['صباحي', 'مسائي', 'عطلة نهاية الأسبوع'].map((time) {
                  return FilterChip(
                    label: Text(time),
                    selected: false,
                    onSelected: (selected) {},
                    selectedColor: AppTheme.darkGreen.withOpacity(0.2),
                    checkmarkColor: AppTheme.darkGreen,
                  );
                }).toList(),
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('إلغاء'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.khakiBrown,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          // Apply filters
                        });
                      },
                      child: Text('تطبيق'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ترتيب الجلسات',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBlue,
                ),
              ),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.star, color: AppTheme.khakiBrown),
                title: Text('الأعلى تقييماً'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by rating
                },
              ),
              ListTile(
                leading: Icon(Icons.schedule, color: AppTheme.darkGreen),
                title: Text('الأقرب زمنياً'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by date
                },
              ),
              ListTile(
                leading: Icon(Icons.people, color: AppTheme.darkBlue),
                title: Text('الأكثر شعبية'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by enrollment
                },
              ),
              ListTile(
                leading: Icon(Icons.attach_money, color: AppTheme.nightBlue),
                title: Text('السعر (من الأقل للأعلى)'),
                onTap: () {
                  Navigator.pop(context);
                  // Sort by price
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCreateRequestDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedCategory = categories[1];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'طلب دورة جديدة',
            style: TextStyle(color: AppTheme.darkBlue),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'عنوان الدورة المطلوبة',
                    hintText: 'مثال: دورة في الذكاء الاصطناعي',
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'وصف مفصل',
                    hintText: 'اشرح ما تريد تعلمه في هذه الدورة...',
                  ),
                ),
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'التصنيف',
                  ),
                  items: categories.skip(1).map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedCategory = value!;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: TextStyle(color: AppTheme.khakiBrown)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم إرسال طلب الدورة بنجاح'),
                    backgroundColor: AppTheme.darkGreen,
                  ),
                );
              },
              child: Text('إرسال الطلب'),
            ),
          ],
        );
      },
    );
  }
}