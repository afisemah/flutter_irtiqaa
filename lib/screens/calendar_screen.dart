// screens/calendar_screen.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../theme/app_theme.dart';
//import '../utils/helpers.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> with TickerProviderStateMixin {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  late TabController _tabController;

  // Sample events data - replace with API calls
  final Map<DateTime, List<CalendarEvent>> _events = {
    DateTime.utc(2024, 9, 20): [
      CalendarEvent('درس البرمجة المتقدمة', '14:00', '16:00', 'course', AppTheme.darkBlue),
      CalendarEvent('ورشة عمل التصميم', '19:00', '21:00', 'workshop', AppTheme.khakiBrown),
    ],
    DateTime.utc(2024, 9, 22): [
      CalendarEvent('امتحان الرياضيات', '10:00', '12:00', 'exam', Colors.red.shade700),
    ],
    DateTime.utc(2024, 9, 25): [
      CalendarEvent('جلسة مراجعة', '15:30', '17:00', 'review', AppTheme.darkGreen),
      CalendarEvent('لقاء مع المرشد', '18:00', '19:00', 'meeting', AppTheme.nightBlue),
    ],
    DateTime.utc(2024, 9, 28): [
      CalendarEvent('مشروع التخرج - عرض', '13:00', '14:30', 'presentation', AppTheme.khakiBrown),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    return _events[DateTime.utc(day.year, day.month, day.day)] ?? [];
  }

  List<CalendarEvent> get _upcomingEvents {
    final now = DateTime.now();
    final upcoming = <CalendarEvent>[];

    _events.forEach((date, events) {
      if (date.isAfter(now) || date.isAtSameMomentAs(DateTime(now.year, now.month, now.day))) {
        for (var event in events) {
          event.date = date;
          upcoming.add(event);
        }
      }
    });

    upcoming.sort((a, b) => a.date!.compareTo(b.date!));
    return upcoming.take(10).toList();
  }

  List<CalendarEvent> get _todayEvents {
    final today = DateTime.now();
    return _getEventsForDay(today);
  }

  Widget _buildCalendarCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: AppTheme.surfaceGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: TableCalendar<CalendarEvent>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: _calendarFormat,
            eventLoader: _getEventsForDay,
            startingDayOfWeek: StartingDayOfWeek.saturday,

            // Header styling
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonShowsNext: false,
              formatButtonDecoration: BoxDecoration(
                color: AppTheme.khakiBrown.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              formatButtonTextStyle: TextStyle(
                color: AppTheme.khakiBrown,
                fontWeight: FontWeight.w600,
              ),
              titleTextStyle: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkBlue,
              ),
              leftChevronIcon: Icon(Icons.chevron_left, color: AppTheme.darkBlue),
              rightChevronIcon: Icon(Icons.chevron_right, color: AppTheme.darkBlue),
            ),

            // Calendar styling
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              weekendTextStyle: TextStyle(color: Colors.red.shade600),
              holidayTextStyle: TextStyle(color: Colors.red.shade600),

              // Today styling
              todayDecoration: BoxDecoration(
                color: AppTheme.khakiBrown.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              todayTextStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),

              // Selected day styling
              selectedDecoration: BoxDecoration(
                color: AppTheme.darkBlue,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),

              // Markers styling
              markersMaxCount: 3,
              markerDecoration: BoxDecoration(
                color: AppTheme.darkGreen,
                shape: BoxShape.circle,
              ),
              markersAnchor: 1.4,
              markerSizeScale: 0.2,
            ),

            // Days of week styling
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: TextStyle(
                color: AppTheme.darkGray,
                fontWeight: FontWeight.w600,
              ),
              weekendStyle: TextStyle(
                color: Colors.red.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),

            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },

            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },

            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(CalendarEvent event, {bool showDate = false}) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            right: BorderSide(color: event.color, width: 4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: event.color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getEventIcon(event.type),
                      color: event.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkGray,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 14, color: AppTheme.darkGray.withOpacity(0.6)),
                            const SizedBox(width: 4),
                            Text(
                              '${event.startTime} - ${event.endTime}',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.darkGray.withOpacity(0.7),
                              ),
                            ),
                            if (showDate && event.date != null) ...[
                              const SizedBox(width: 12),
                              Icon(Icons.calendar_today, size: 14, color: AppTheme.darkGray.withOpacity(0.6)),
                              const SizedBox(width: 4),
                              Text(
                                DateHelper.formatDate(event.date!),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.darkGray.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: event.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getEventTypeText(event.type),
                      style: TextStyle(
                        fontSize: 10,
                        color: event.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildEventAction(
                    'تفاصيل',
                    Icons.info_outline,
                        () => _showEventDetails(event),
                  ),
                  _buildEventAction(
                    'تذكير',
                    Icons.notifications_none,
                        () => _setReminder(event),
                  ),
                  _buildEventAction(
                    'مشاركة',
                    Icons.share,
                        () => _shareEvent(event),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventAction(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AppTheme.darkGray.withOpacity(0.7)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.darkGray.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.khakiBrown.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 60, color: AppTheme.khakiBrown),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.darkGray.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDayEvents() {
    if (_selectedDay == null) {
      return _buildEmptyState(
        'يرجى اختيار يوم',
        Icons.calendar_today_outlined,
      );
    }

    final events = _getEventsForDay(_selectedDay!);

    if (events.isEmpty) {
      return _buildEmptyState(
        'لا توجد أحداث في هذا اليوم',
        Icons.event_busy_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        return _buildEventCard(events[index]);
      },
    );
  }

  Widget _buildUpcomingEvents() {
    final upcoming = _upcomingEvents;

    if (upcoming.isEmpty) {
      return _buildEmptyState(
        'لا توجد أحداث قادمة',
        Icons.event_note_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: upcoming.length,
      itemBuilder: (context, index) {
        return _buildEventCard(upcoming[index], showDate: true);
      },
    );
  }

  Widget _buildTodayEvents() {
    final today = _todayEvents;

    if (today.isEmpty) {
      return _buildEmptyState(
        'لا توجد أحداث اليوم',
        Icons.today_outlined,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: today.length,
      itemBuilder: (context, index) {
        return _buildEventCard(today[index]);
      },
    );
  }

  Widget _buildStatsCard() {
    final totalEvents = _events.values.fold<int>(0, (sum, events) => sum + events.length);
    final upcomingCount = _upcomingEvents.length;
    final todayCount = _todayEvents.length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics_outlined, color: AppTheme.darkBlue, size: 24),
                const SizedBox(width: 12),
                Text(
                  'إحصائيات الأحداث',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('إجمالي الأحداث', totalEvents.toString(), AppTheme.darkBlue),
                ),
                Expanded(
                  child: _buildStatItem('أحداث اليوم', todayCount.toString(), AppTheme.darkGreen),
                ),
                Expanded(
                  child: _buildStatItem('القادمة', upcomingCount.toString(), AppTheme.khakiBrown),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.darkGray.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getEventIcon(String type) {
    switch (type) {
      case 'course': return Icons.school;
      case 'workshop': return Icons.build;
      case 'exam': return Icons.quiz;
      case 'review': return Icons.rate_review;
      case 'meeting': return Icons.people;
      case 'presentation': return Icons.present_to_all;
      default: return Icons.event;
    }
  }

  String _getEventTypeText(String type) {
    switch (type) {
      case 'course': return 'درس';
      case 'workshop': return 'ورشة';
      case 'exam': return 'امتحان';
      case 'review': return 'مراجعة';
      case 'meeting': return 'لقاء';
      case 'presentation': return 'عرض';
      default: return 'حدث';
    }
  }

  void _showEventDetails(CalendarEvent event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(_getEventIcon(event.type), color: event.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  event.title,
                  style: TextStyle(color: AppTheme.darkBlue),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(Icons.access_time, 'التوقيت', '${event.startTime} - ${event.endTime}'),
              if (event.date != null)
                _buildDetailRow(Icons.calendar_today, 'التاريخ', DateHelper.formatDate(event.date!)),
              _buildDetailRow(Icons.category, 'النوع', _getEventTypeText(event.type)),
              const SizedBox(height: 12),
              const Text(
                'وصف الحدث:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'هذا حدث مهم في جدولك الأكاديمي. تأكد من الحضور في الوقت المحدد.',
                style: TextStyle(color: AppTheme.darkGray.withOpacity(0.8)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إغلاق', style: TextStyle(color: AppTheme.khakiBrown)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _setReminder(event);
              },
              child: const Text('تذكير'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.darkGray.withOpacity(0.6)),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppTheme.darkGray.withOpacity(0.8)),
            ),
          ),
        ],
      ),
    );
  }

  void _setReminder(CalendarEvent event) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'تذكير',
            style: TextStyle(color: AppTheme.darkBlue),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('متى تريد أن نذكرك بـ "${event.title}"؟'),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.timer, color: AppTheme.darkGreen),
                title: const Text('قبل 15 دقيقة'),
                onTap: () {
                  Navigator.pop(context);
                  _showReminderSet('15 دقيقة');
                },
              ),
              ListTile(
                leading: Icon(Icons.timer, color: AppTheme.khakiBrown),
                title: const Text('قبل ساعة'),
                onTap: () {
                  Navigator.pop(context);
                  _showReminderSet('ساعة');
                },
              ),
              ListTile(
                leading: Icon(Icons.calendar_today, color: AppTheme.nightBlue),
                title: const Text('قبل يوم'),
                onTap: () {
                  Navigator.pop(context);
                  _showReminderSet('يوم');
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: TextStyle(color: AppTheme.khakiBrown)),
            ),
          ],
        );
      },
    );
  }

  void _showReminderSet(String timing) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تعيين تذكير قبل $timing'),
        backgroundColor: AppTheme.darkGreen,
        action: SnackBarAction(
          label: 'تراجع',
          textColor: Colors.white,
          onPressed: () {
            // Undo reminder logic here
          },
        ),
      ),
    );
  }

  void _shareEvent(CalendarEvent event) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم نسخ تفاصيل الحدث'),
        backgroundColor: AppTheme.darkBlue,
      ),
    );
  }

  void _showAddEventDialog() {
    final titleController = TextEditingController();
    String selectedType = 'course';
    DateTime selectedDate = _selectedDay ?? DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime = TimeOfDay(
      hour: TimeOfDay.now().hour + 1,
      minute: TimeOfDay.now().minute,
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'إضافة حدث جديد',
                style: TextStyle(color: AppTheme.darkBlue),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'عنوان الحدث',
                        hintText: 'مثال: درس الرياضيات',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: 'نوع الحدث'),
                      items: const [
                        DropdownMenuItem(value: 'course', child: Text('درس')),
                        DropdownMenuItem(value: 'workshop', child: Text('ورشة عمل')),
                        DropdownMenuItem(value: 'exam', child: Text('امتحان')),
                        DropdownMenuItem(value: 'review', child: Text('مراجعة')),
                        DropdownMenuItem(value: 'meeting', child: Text('لقاء')),
                        DropdownMenuItem(value: 'presentation', child: Text('عرض')),
                      ],
                      onChanged: (value) => setDialogState(() => selectedType = value!),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            title: const Text('وقت البداية'),
                            subtitle: Text(startTime.format(context)),
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (time != null) {
                                setDialogState(() => startTime = time);
                              }
                            },
                          ),
                        ),
                        Expanded(
                          child: ListTile(
                            title: const Text('وقت النهاية'),
                            subtitle: Text(endTime.format(context)),
                            onTap: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: endTime,
                              );
                              if (time != null) {
                                setDialogState(() => endTime = time);
                              }
                            },
                          ),
                        ),
                      ],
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
                    if (titleController.text.trim().isNotEmpty) {
                      _addEvent(titleController.text.trim(), selectedType, selectedDate, startTime, endTime);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('إضافة'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _addEvent(String title, String type, DateTime date, TimeOfDay startTime, TimeOfDay endTime) {
    final eventDate = DateTime.utc(date.year, date.month, date.day);
    final newEvent = CalendarEvent(
      title,
      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
      '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
      type,
      _getEventColor(type),
    );

    setState(() {
      if (_events[eventDate] != null) {
        _events[eventDate]!.add(newEvent);
      } else {
        _events[eventDate] = [newEvent];
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم إضافة الحدث بنجاح'),
        backgroundColor: AppTheme.darkGreen,
      ),
    );
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'course': return AppTheme.darkBlue;
      case 'workshop': return AppTheme.khakiBrown;
      case 'exam': return Colors.red.shade700;
      case 'review': return AppTheme.darkGreen;
      case 'meeting': return AppTheme.nightBlue;
      case 'presentation': return AppTheme.khakiBrown;
      default: return AppTheme.darkGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.smokeyWhite,
      appBar: AppBar(
        title: const Text('التقويم'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
            tooltip: 'اليوم',
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _showAddEventDialog,
            tooltip: 'إضافة حدث',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildCalendarCard(),
          ),

          // Stats Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildStatsCard(),
          ),

          const SizedBox(height: 16),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.darkBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.darkGray,
              tabs: const [
                Tab(text: 'اليوم المحدد'),
                Tab(text: 'القادمة'),
                Tab(text: 'اليوم'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSelectedDayEvents(),
                _buildUpcomingEvents(),
                _buildTodayEvents(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Calendar Event Model
class CalendarEvent {
  final String title;
  final String startTime;
  final String endTime;
  final String type;
  final Color color;
  DateTime? date;

  CalendarEvent(this.title, this.startTime, this.endTime, this.type, this.color, {this.date});

  @override
  String toString() => title;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalendarEvent &&
        other.title == title &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.type == type &&
        other.color == color &&
        other.date == date;
  }

  @override
  int get hashCode {
    return title.hashCode ^
    startTime.hashCode ^
    endTime.hashCode ^
    type.hashCode ^
    color.hashCode ^
    date.hashCode;
  }
}

// Helper class for date formatting (add to utils/helpers.dart)
class DateHelper {
  static String formatDate(DateTime date) {
    const arabicMonths = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];

    const arabicDays = [
      'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس',
      'الجمعة', 'السبت', 'الأحد'
    ];

    String dayName = arabicDays[date.weekday - 1];
    String monthName = arabicMonths[date.month - 1];

    return '$dayName، ${date.day} $monthName ${date.year}';
  }

  static String formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static String formatTimeFromTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}