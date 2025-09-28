import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../models/formation_models.dart';
import '../providers/formation_provider.dart';
import 'formation_details_screen.dart';

class FormationsListScreen extends StatefulWidget {
  const FormationsListScreen({Key? key}) : super(key: key);

  @override
  State<FormationsListScreen> createState() => _FormationsListScreenState();
}

class _FormationsListScreenState extends State<FormationsListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  bool _isSearchActive = false;
  String _currentFilter = 'all'; // all, open, registered, upcoming, completed

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadInitialData();
  }

  void _initializeControllers() {
    _tabController = TabController(length: 3, vsync: this);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FormationProvider>().loadAllData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildAppBar(innerBoxIsScrolled),
          if (!_isSearchActive) _buildFilterBar(),
        ],
        body: Consumer<FormationProvider>(
          builder: (context, provider, child) {
            if (provider.error != null) {
              return _buildErrorState(provider);
            }

            if (_isSearchActive && provider.lastSearchQuery.isNotEmpty) {
              return _buildSearchResults(provider);
            }

            return FadeTransition(
              opacity: _fadeAnimation,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildBatchesTab(provider),
                  _buildCoursesTab(provider), // ✅ CHANGÉ de Sessions à Courses
                  _buildIndividualsTab(provider),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  // ✅ APPBAR MODIFIÉE avec titre en haut
  Widget _buildAppBar(bool innerBoxIsScrolled) {
    return SliverAppBar(
      expandedHeight: _isSearchActive ? 120 : 200, // Augmenté pour le titre
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: Theme.of(context).primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor.withOpacity(0.8),
              ],
            ),
          ),
          // ✅ TITRE EN HAUT dans le background
          child: _isSearchActive
              ? null
              : SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ TITRE PRINCIPAL "التكوينات المتاحة"
                  const Text(
                    'التكوينات المتاحة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 1),
                          blurRadius: 3,
                          color: Colors.black26,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Sous-titre
                  Text(
                    'اختر نوع التكوين المناسب لك',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Title seulement pour la recherche
        title: _isSearchActive ? _buildSearchField() : null,
        titlePadding: _isSearchActive
            ? const EdgeInsets.only(left: 16, right: 16, bottom: 16)
            : EdgeInsets.zero,
      ),
      actions: [
        IconButton(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isSearchActive ? Icons.close : Icons.search,
              key: ValueKey(_isSearchActive),
              color: Colors.white,
            ),
          ),
          onPressed: _toggleSearch,
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'refresh',
              child: Row(
                children: [
                  Icon(Icons.refresh, color: Colors.teal),
                  SizedBox(width: 8),
                  Text('تحديث البيانات'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'filter',
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: Colors.teal),
                  SizedBox(width: 8),
                  Text('تصفية النتائج'),
                ],
              ),
            ),
          ],
        ),
      ],
      bottom: _isSearchActive
          ? null
          : TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 13,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        tabs: const [
          Tab(
            icon: Icon(Icons.groups),
            text: 'الدفعات',
          ),
          Tab(
            icon: Icon(Icons.school), // ✅ CHANGÉ de video_call à school
            text: 'الدورات', // ✅ CHANGÉ de الجلسات à الدورات
          ),
          Tab(
            icon: Icon(Icons.person),
            text: 'فردي',
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'البحث في التكوينات...',
          hintStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(Icons.search, color: Colors.white70),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
        onChanged: _performSearch,
      ),
    );
  }

  Widget _buildFilterBar() {
    return SliverToBoxAdapter(
      child: Container(
        height: 60,
        color: Colors.white,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            _buildFilterChip('all', 'الكل', Icons.list),
            _buildFilterChip('open', 'مفتوح للتسجيل', Icons.lock_open),
            _buildFilterChip('registered', 'مسجل فيها', Icons.check_circle),
            _buildFilterChip('upcoming', 'قادمة', Icons.schedule),
            _buildFilterChip('completed', 'مكتملة', Icons.done_all),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, IconData icon) {
    final isSelected = _currentFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        onSelected: (selected) => _applyFilter(value),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
        checkmarkColor: Theme.of(context).primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[600],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildBatchesTab(FormationProvider provider) {
    if (provider.isLoadingBatches) {
      return _buildShimmerList();
    }

    final filteredBatches = _filterBatches(provider.availableBatches, provider);

    if (filteredBatches.isEmpty) {
      return _buildEmptyState(
        'لا توجد دفعات متاحة',
        Icons.groups,
        'سيتم إضافة دفعات جديدة قريباً',
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadBatches(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredBatches.length,
        itemBuilder: (context, index) => _buildBatchCard(filteredBatches[index], provider),
      ),
    );
  }

  // ✅ CHANGÉ de _buildSessionsTab à _buildCoursesTab
  Widget _buildCoursesTab(FormationProvider provider) {
    if (provider.isLoadingSessions) {
      return _buildShimmerList();
    }

    final filteredCourses = _filterSessions(provider.availableSessions, provider);

    if (filteredCourses.isEmpty) {
      return _buildEmptyState(
        'لا توجد دورات متاحة', // ✅ CHANGÉ de جلسات à دورات
        Icons.school, // ✅ CHANGÉ de video_call à school
        'سيتم إضافة دورات جديدة قريباً', // ✅ CHANGÉ de جلسات à دورات
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadSessions(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredCourses.length,
        itemBuilder: (context, index) => _buildCourseCard(filteredCourses[index], provider), // ✅ CHANGÉ
      ),
    );
  }

  Widget _buildIndividualsTab(FormationProvider provider) {
    if (provider.isLoadingIndividuals) {
      return _buildShimmerList();
    }

    final filteredIndividuals = _filterIndividuals(provider.availableIndividuals, provider);

    if (filteredIndividuals.isEmpty) {
      return _buildEmptyState(
        'لا توجد تكوينات فردية متاحة',
        Icons.person,
        'سيتم إضافة تكوينات فردية جديدة قريباً',
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadIndividualTrainings(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredIndividuals.length,
        itemBuilder: (context, index) => _buildIndividualCard(filteredIndividuals[index], provider),
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => _buildShimmerCard(),
      ),
    );
  }

  Widget _buildShimmerCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 20, width: 200, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 16, width: 150, color: Colors.white),
            const SizedBox(height: 12),
            Container(height: 14, width: double.infinity, color: Colors.white),
            const SizedBox(height: 4),
            Container(height: 14, width: 250, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(FormationProvider provider) {
    if (provider.isSearching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('جاري البحث...'),
          ],
        ),
      );
    }

    if (provider.searchResults.isEmpty) {
      return _buildEmptyState(
        'لا توجد نتائج للبحث',
        Icons.search_off,
        'جرب كلمات مفتاحية مختلفة',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.searchResults.length,
      itemBuilder: (context, index) {
        final formation = provider.searchResults[index];
        return _buildFormationCard(formation, provider);
      },
    );
  }

  Widget _buildEmptyState(String title, IconData icon, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(FormationProvider provider) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'حدث خطأ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                provider.clearError();
                provider.loadAllData();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchCard(BatchFormation batch, FormationProvider provider) {
    final isRegistered = provider.isRegisteredToBatch(batch.batchId);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToDetails(batch, FormationType.batch),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.blue.withOpacity(0.02),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader('دفعة جماعية', Colors.blue, isRegistered),
                const SizedBox(height: 12),
                _buildCardTitle(batch.batchName),
                _buildCardSubtitle(batch.program?.programName),
                if (batch.description != null) _buildCardDescription(batch.description!),
                const SizedBox(height: 16),
                _buildCardInfo([
                  _buildInfoItem(Icons.calendar_today, 'البداية: ${_formatDate(batch.startDate)}'),
                  _buildInfoItem(Icons.people, '${batch.currentRegistrations} مسجل'),
                ]),
                const SizedBox(height: 12),
                _buildCardFooter(batch.isRegistrationOpen),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ CHANGÉ de _buildSessionCard à _buildCourseCard avec terminologie mise à jour
  Widget _buildCourseCard(SessionFormation course, FormationProvider provider) {
    final isRegistered = provider.isRegisteredToSession(course.sessionId);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToDetails(course, FormationType.session),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.orange.withOpacity(0.02),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader('دورة تدريبية', Colors.orange, isRegistered), // ✅ CHANGÉ
                const SizedBox(height: 12),
                _buildCardTitle(course.sessionName),
                _buildCardSubtitle(course.program?.programName),
                if (course.description != null) _buildCardDescription(course.description!),
                const SizedBox(height: 16),
                _buildCardInfo([
                  _buildInfoItem(Icons.calendar_today, 'البداية: ${_formatDate(course.startDate)}'),
                  _buildInfoItem(Icons.people, '${course.currentRegistrations} مسجل'),
                  _buildInfoItem(Icons.school, 'دورة تعليمية'), // ✅ CHANGÉ
                ]),
                const SizedBox(height: 12),
                _buildCardFooter(course.isRegistrationOpen),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIndividualCard(IndividualTraining individual, FormationProvider provider) {
    final isRegistered = provider.isRegisteredToIndividual(individual.individualId);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToDetails(individual, FormationType.individual),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.purple.withOpacity(0.02),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader('تكوين فردي', Colors.purple, isRegistered),
                const SizedBox(height: 12),
                _buildCardTitle(individual.individualName),
                _buildCardSubtitle(individual.program?.programName),
                if (individual.description != null) _buildCardDescription(individual.description!),
                const SizedBox(height: 16),
                _buildCardInfo([
                  _buildInfoItem(Icons.person, 'تكوين شخصي مخصص'),
                  _buildInfoItem(Icons.schedule, 'جدول مرن'),
                  _buildInfoItem(Icons.star, 'متابعة فردية'),
                ]),
                const SizedBox(height: 12),
                _buildCardFooter(individual.isRegistrationOpen),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormationCard(dynamic formation, FormationProvider provider) {
    if (formation is BatchFormation) {
      return _buildBatchCard(formation, provider);
    } else if (formation is SessionFormation) {
      return _buildCourseCard(formation, provider); // ✅ CHANGÉ
    } else if (formation is IndividualTraining) {
      return _buildIndividualCard(formation, provider);
    }
    return const SizedBox.shrink();
  }

  Widget _buildCardHeader(String type, Color color, bool isRegistered) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            type,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Spacer(),
        if (isRegistered)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 14, color: Colors.green),
                SizedBox(width: 4),
                Text(
                  'مسجل',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCardTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildCardSubtitle(String? subtitle) {
    if (subtitle == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCardDescription(String description) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[700],
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildCardInfo(List<Widget> items) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: items,
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildCardFooter(bool isOpen) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isOpen ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOpen ? Icons.lock_open : Icons.lock,
                size: 14,
                color: isOpen ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                isOpen ? 'مفتوح للتسجيل' : 'مغلق',
                style: TextStyle(
                  color: isOpen ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return Consumer<FormationProvider>(
      builder: (context, provider, child) {
        return FloatingActionButton.extended(
          onPressed: provider.isLoading ? null : () => provider.refreshAllData(),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: provider.isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(Icons.refresh),
          ),
          label: Text(provider.isLoading ? 'جاري التحديث...' : 'تحديث'),
          backgroundColor: provider.isLoading
              ? Colors.grey
              : Theme.of(context).primaryColor,
        );
      },
    );
  }

  // Helper Methods
  void _toggleSearch() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        _searchController.clear();
        context.read<FormationProvider>().clearSearch();
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      context.read<FormationProvider>().clearSearch();
    } else {
      context.read<FormationProvider>().searchAllFormations(query);
    }
  }

  void _applyFilter(String filter) {
    setState(() {
      _currentFilter = filter;
    });
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh':
        context.read<FormationProvider>().refreshAllData();
        break;
      case 'filter':
        _showFilterDialog();
        break;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية النتائج'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('عرض الكل'),
              trailing: _currentFilter == 'all' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                _applyFilter('all');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_open, color: Colors.green),
              title: const Text('مفتوح للتسجيل'),
              trailing: _currentFilter == 'open' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                _applyFilter('open');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.blue),
              title: const Text('مسجل فيها'),
              trailing: _currentFilter == 'registered' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                _applyFilter('registered');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule, color: Colors.orange),
              title: const Text('قادمة'),
              trailing: _currentFilter == 'upcoming' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                _applyFilter('upcoming');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.done_all, color: Colors.grey),
              title: const Text('مكتملة'),
              trailing: _currentFilter == 'completed' ? const Icon(Icons.check, color: Colors.green) : null,
              onTap: () {
                _applyFilter('completed');
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  // Filter Methods - CORRECTED
  List<BatchFormation> _filterBatches(List<BatchFormation> batches, FormationProvider provider) {
    switch (_currentFilter) {
      case 'open':
        return batches.where((batch) => batch.isRegistrationOpen).toList();
      case 'registered':
        return batches.where((batch) => provider.isRegisteredToBatch(batch.batchId)).toList();
      case 'upcoming':
        return batches.where((batch) {
          try {
            final startDate = DateTime.parse(batch.startDate);
            return startDate.isAfter(DateTime.now());
          } catch (e) {
            return false;
          }
        }).toList();
      case 'completed':
        return batches.where((batch) => batch.isCompleted).toList();
      default:
        return batches;
    }
  }

  List<SessionFormation> _filterSessions(List<SessionFormation> sessions, FormationProvider provider) {
    switch (_currentFilter) {
      case 'open':
        return sessions.where((session) => session.isRegistrationOpen).toList();
      case 'registered':
        return sessions.where((session) => provider.isRegisteredToSession(session.sessionId)).toList();
      case 'upcoming':
        return sessions.where((session) {
          try {
            final startDate = DateTime.parse(session.startDate);
            return startDate.isAfter(DateTime.now());
          } catch (e) {
            return false;
          }
        }).toList();
      case 'completed':
        return sessions.where((session) => session.isCompleted).toList();
      default:
        return sessions;
    }
  }

  List<IndividualTraining> _filterIndividuals(List<IndividualTraining> individuals, FormationProvider provider) {
    switch (_currentFilter) {
      case 'open':
        return individuals.where((individual) => individual.isRegistrationOpen).toList();
      case 'registered':
        return individuals.where((individual) => provider.isRegisteredToIndividual(individual.individualId)).toList();
      case 'upcoming':
        return individuals.where((individual) {
          try {
            final startDate = DateTime.parse(individual.startDate);
            return startDate.isAfter(DateTime.now());
          } catch (e) {
            return false;
          }
        }).toList();
      case 'completed':
        return individuals.where((individual) => individual.isCompleted).toList();
      default:
        return individuals;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = date.difference(now).inDays;

      if (difference == 0) {
        return 'اليوم';
      } else if (difference == 1) {
        return 'غداً';
      } else if (difference == -1) {
        return 'أمس';
      } else if (difference > 0 && difference <= 7) {
        return 'خلال $difference أيام';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateString;
    }
  }

  void _navigateToDetails(dynamic formation, FormationType type) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => FormationDetailsScreen(
          formation: formation,
          formationType: type,
        ),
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
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }
}