// screens/today_course_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class TodayCourseScreen extends StatefulWidget {
  @override
  _TodayCourseScreenState createState() => _TodayCourseScreenState();
}

class _TodayCourseScreenState extends State<TodayCourseScreen> {
  Map<String, dynamic>? todayCourse;
  bool _isLoading = true;
  int currentLessonIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadTodayCourse();
  }

  Future<void> _loadTodayCourse() async {
    // Simulate API call with sample data
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      todayCourse = {
        'id': '1',
        'title': 'أساسيات البرمجة بـ Flutter',
        'description': 'في هذا الدرس سنتعلم الأساسيات المهمة لتطوير تطبيقات الهاتف المحمول باستخدام Flutter، بما في ذلك الويدجت والتخطيط وإدارة الحالة.',
        'instructor': 'د. أحمد محمد',
        'time': '14:00',
        'duration': 90,
        'level': 'مبتدئ',
        'rating': 4.8,
        'studentsCount': 245,
        'progress': 65,
        'lessons': [
          {
            'id': '1',
            'title': 'مقدمة عن Flutter',
            'duration': '15 دقيقة',
            'completed': true,
            'type': 'video'
          },
          {
            'id': '2',
            'title': 'إعداد بيئة التطوير',
            'duration': '20 دقيقة',
            'completed': true,
            'type': 'video'
          },
          {
            'id': '3',
            'title': 'الويدجت الأساسية',
            'duration': '25 دقيقة',
            'completed': false,
            'type': 'video'
          },
          {
            'id': '4',
            'title': 'التطبيق العملي',
            'duration': '30 دقيقة',
            'completed': false,
            'type': 'practice'
          }
        ]
      };
      _isLoading = false;
    });
  }

  Widget _buildCourseHeader() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: AppTheme.primaryGradient,
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.school,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          todayCourse!['title'] ?? '',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            SizedBox(width: 4),
                            Text(
                              '${todayCourse!['rating']}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(width: 12),
                            Icon(Icons.people, color: Colors.white.withOpacity(0.7), size: 16),
                            SizedBox(width: 4),
                            Text(
                              '${todayCourse!['studentsCount']} طالب',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                todayCourse!['description'] ?? '',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.6,
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  _buildInfoChip(
                    Icons.access_time,
                    'الوقت: ${todayCourse!['time'] ?? ''}',
                  ),
                  SizedBox(width: 12),
                  _buildInfoChip(
                    Icons.timer_outlined,
                    '${todayCourse!['duration'] ?? ''} دقيقة',
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoChip(
                    Icons.person_outline,
                    todayCourse!['instructor'] ?? '',
                  ),
                  SizedBox(width: 12),
                  _buildInfoChip(
                    Icons.signal_cellular_alt,
                    todayCourse!['level'] ?? '',
                  ),
                ],
              ),
              SizedBox(height: 24),

              // Progress Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'التقدم في الدورة',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${todayCourse!['progress']}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (todayCourse!['progress'] ?? 0) / 100.0,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ],
              ),

              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _startCourse();
                  },
                  icon: Icon(Icons.play_arrow, size: 20),
                  label: Text(
                    'متابعة التعلم',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.darkBlue,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    elevation: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonsList() {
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
                Icon(Icons.playlist_play, color: AppTheme.darkBlue, size: 24),
                SizedBox(width: 12),
                Text(
                  'محتوى الدرس',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBlue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ...List.generate(
              todayCourse!['lessons'].length,
                  (index) => _buildLessonItem(todayCourse!['lessons'][index], index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonItem(Map<String, dynamic> lesson, int index) {
    final isCompleted = lesson['completed'] == true;
    final isCurrent = index == currentLessonIndex;
    final isLocked = index > currentLessonIndex + 1;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(
          color: isCurrent
              ? AppTheme.darkBlue.withOpacity(0.3)
              : Colors.transparent,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        color: isCurrent
            ? AppTheme.darkBlue.withOpacity(0.05)
            : null,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppTheme.darkGreen.withOpacity(0.1)
                : isCurrent
                ? AppTheme.darkBlue.withOpacity(0.1)
                : isLocked
                ? Colors.grey.withOpacity(0.1)
                : AppTheme.khakiBrown.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? Icon(Icons.check, color: AppTheme.darkGreen, size: 20)
                : isCurrent
                ? Icon(Icons.play_arrow, color: AppTheme.darkBlue, size: 20)
                : isLocked
                ? Icon(Icons.lock, color: Colors.grey, size: 20)
                : Text(
              '${index + 1}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.khakiBrown,
              ),
            ),
          ),
        ),
        title: Text(
          lesson['title'] ?? '',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isLocked
                ? AppTheme.darkGray.withOpacity(0.5)
                : AppTheme.darkGray,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              lesson['type'] == 'video' ? Icons.play_circle_outline : Icons.code,
              size: 16,
              color: AppTheme.darkGray.withOpacity(0.6),
            ),
            SizedBox(width: 4),
            Text(
              lesson['duration'] ?? '',
              style: TextStyle(
                color: AppTheme.darkGray.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
            if (lesson['type'] == 'practice') ...[
              SizedBox(width: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.khakiBrown.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'تطبيق عملي',
                  style: TextStyle(
                    color: AppTheme.khakiBrown,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: isCompleted
            ? Container(
          padding: EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.darkGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_circle,
            color: AppTheme.darkGreen,
            size: 20,
          ),
        )
            : isCurrent
            ? Container(
          padding: EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.darkBlue.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.play_circle_filled,
            color: AppTheme.darkBlue,
            size: 20,
          ),
        )
            : null,
        onTap: isLocked ? null : () => _startLesson(index),
      ),
    );
  }

  Widget _buildEmptyState() {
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
          SizedBox(height: 20),
          Text(
            'لا يوجد درس مجدول لليوم',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGray,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'تحقق من التقويم لمعرفة الدروس القادمة',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.darkGray.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.calendar_today),
            label: Text('عرض التقويم'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.khakiBrown,
              side: BorderSide(color: AppTheme.khakiBrown),
            ),
          ),
        ],
      ),
    );
  }

  void _startCourse() {
    // Navigate to course player or continue from current lesson
    _startLesson(currentLessonIndex);
  }

  void _startLesson(int index) {
    setState(() {
      currentLessonIndex = index;
    });

    // Here you would typically navigate to a lesson player screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('بدء الدرس: ${todayCourse!['lessons'][index]['title']}'),
        backgroundColor: AppTheme.darkBlue,
        action: SnackBarAction(
          label: 'فتح',
          textColor: Colors.white,
          onPressed: () {
            // Navigate to lesson player
            _openLessonPlayer(index);
          },
        ),
      ),
    );
  }

  void _openLessonPlayer(int index) {
    // This would typically open a full-screen lesson player
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _buildLessonPlayerDialog(index),
        fullscreenDialog: true,  // ✅ Paramètre valide
      ),
    );
  }

  Widget _buildLessonPlayerDialog(int index) {
    final lesson = todayCourse!['lessons'][index];

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson['title']),
        actions: [
          IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Video/Content Player Placeholder
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      lesson['type'] == 'video'
                          ? Icons.play_circle_filled
                          : Icons.code,
                      color: Colors.white,
                      size: 60,
                    ),
                    SizedBox(height: 12),
                    Text(
                      lesson['type'] == 'video'
                          ? 'مشغل الفيديو'
                          : 'بيئة البرمجة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // Lesson Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson['title'],
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkBlue,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 16, color: AppTheme.khakiBrown),
                        SizedBox(width: 4),
                        Text(
                          lesson['duration'],
                          style: TextStyle(color: AppTheme.khakiBrown),
                        ),
                        SizedBox(width: 16),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.darkGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            lesson['type'] == 'video' ? 'فيديو' : 'تطبيق عملي',
                            style: TextStyle(
                              color: AppTheme.darkGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),

                    // Sample lesson content
                    Text(
                      'محتوى الدرس',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGray,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'في هذا الدرس سوف تتعلم المفاهيم الأساسية والمهارات اللازمة. سنغطي الموضوعات التالية:\n\n'
                          '• المفهوم الأساسي\n'
                          '• الأمثلة العملية\n'
                          '• التطبيق المباشر\n'
                          '• الممارسة والتقييم',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: AppTheme.darkGray,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Add notes
                      _showNotesDialog(lesson['title']);
                    },
                    icon: Icon(Icons.note_add),
                    label: Text('إضافة ملاحظة'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.khakiBrown,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Mark as complete
                      _markLessonComplete(index);
                    },
                    icon: Icon(Icons.check),
                    label: Text('إكمال الدرس'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.darkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showNotesDialog(String lessonTitle) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ملاحظات على: $lessonTitle'),
        content: TextField(
          controller: notesController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'اكتب ملاحظاتك هنا...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم حفظ الملاحظة'),
                  backgroundColor: AppTheme.darkGreen,
                ),
              );
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _markLessonComplete(int index) {
    setState(() {
      todayCourse!['lessons'][index]['completed'] = true;

      // Update progress
      int completedLessons = todayCourse!['lessons'].where((lesson) => lesson['completed'] == true).length;
      int totalLessons = todayCourse!['lessons'].length;
      todayCourse!['progress'] = ((completedLessons / totalLessons) * 100).round();

      // Move to next lesson
      if (index < todayCourse!['lessons'].length - 1) {
        currentLessonIndex = index + 1;
      }
    });

    Navigator.of(context).pop(); // Close lesson player

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم إكمال الدرس بنجاح!'),
        backgroundColor: AppTheme.darkGreen,
        action: SnackBarAction(
          label: 'التالي',
          textColor: Colors.white,
          onPressed: () {
            if (currentLessonIndex < todayCourse!['lessons'].length) {
              _startLesson(currentLessonIndex);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: Text('درس اليوم'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark_border),
            onPressed: () {
              // Add to bookmarks
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم إضافة الدرس إلى المفضلة'),
                  backgroundColor: AppTheme.khakiBrown,
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () {
              // Share course
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم نسخ رابط الدرس'),
                  backgroundColor: AppTheme.darkBlue,
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(color: AppTheme.darkBlue),
      )
          : todayCourse == null
          ? _buildEmptyState()
          : RefreshIndicator(
        onRefresh: _loadTodayCourse,
        color: AppTheme.darkBlue,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Header
              _buildCourseHeader(),

              SizedBox(height: 24),

              // Lessons List
              _buildLessonsList(),

              SizedBox(height: 24),

              // Quick Actions
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إجراءات سريعة',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBlue,
                        ),
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم تحميل المواد'),
                                    backgroundColor: AppTheme.darkGreen,
                                  ),
                                );
                              },
                              icon: Icon(Icons.download),
                              label: Text('تحميل المواد'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.darkGreen,
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _showNotesDialog(todayCourse!['title']);
                              },
                              icon: Icon(Icons.note_add),
                              label: Text('ملاحظاتي'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.khakiBrown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}