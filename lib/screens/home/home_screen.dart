import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/token_storage.dart';
import '../auth/login_screen.dart';
import '../attendance/attendance_screen.dart';
import '../leaves/leaves_screen.dart';
import '../payroll/payroll_screen.dart';
import '../requests/requests_screen.dart';
import 'approvals_screen.dart';
import 'appraisals_screen.dart';
import '../../core/services/api_service.dart';
import '../../core/constants/api_constants.dart';
import '../../models/dashboard_stats_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    _DashboardTab(),
    AttendanceScreen(),
    LeavesScreen(),
    PayrollScreen(),
    RequestsScreen(),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildBottomNav() {
    return CurvedNavigationBar(
      backgroundColor: AppColors.background,
      color: AppColors.surface,
      buttonBackgroundColor: AppColors.primary,
      animationDuration: const Duration(milliseconds: 300),
      index: _currentIndex,
      items: [
        CurvedNavigationBarItem(
          child: Icon(Icons.home_rounded, color: _currentIndex == 0 ? Colors.white : AppColors.textSecondary, size: 28),
          label: 'الرئيسية',
          labelStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: _currentIndex == 0 ? FontWeight.w700 : FontWeight.w400,
            color: _currentIndex == 0 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        CurvedNavigationBarItem(
          child: Icon(Icons.fingerprint_rounded, color: _currentIndex == 1 ? Colors.white : AppColors.textSecondary, size: 28),
          label: 'الحضور',
          labelStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: _currentIndex == 1 ? FontWeight.w700 : FontWeight.w400,
            color: _currentIndex == 1 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        CurvedNavigationBarItem(
          child: Icon(Icons.event_available_rounded, color: _currentIndex == 2 ? Colors.white : AppColors.textSecondary, size: 28),
          label: 'الإجازات',
          labelStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: _currentIndex == 2 ? FontWeight.w700 : FontWeight.w400,
            color: _currentIndex == 2 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        CurvedNavigationBarItem(
          child: Icon(Icons.receipt_long_rounded, color: _currentIndex == 3 ? Colors.white : AppColors.textSecondary, size: 28),
          label: 'الراتب',
          labelStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: _currentIndex == 3 ? FontWeight.w700 : FontWeight.w400,
            color: _currentIndex == 3 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        CurvedNavigationBarItem(
          child: Icon(Icons.inbox_rounded, color: _currentIndex == 4 ? Colors.white : AppColors.textSecondary, size: 28),
          label: 'الطلبات',
          labelStyle: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 10,
            fontWeight: _currentIndex == 4 ? FontWeight.w700 : FontWeight.w400,
            color: _currentIndex == 4 ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
    );
  }
}

// ─── تبويب الرئيسية ────────────────────────────────────────────
class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  String _fullName = '';
  String _role = '';
  DashboardStatsModel? _stats;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final name = await TokenStorage.getFullName();
    final role = await TokenStorage.getRole();
    if (mounted) {
      setState(() {
        _fullName = name ?? '';
        _role = _mapRole(role ?? '');
      });
    }

    final api = ApiService();
    final res = await api.get(ApiConstants.dashboardStats);
    if (mounted) {
      setState(() {
        _loadingStats = false;
        if (res.success && res.data != null && res.data['data'] != null) {
          _stats = DashboardStatsModel.fromJson(res.data['data']);
        }
      });
    }
  }

  String _mapRole(String r) {
    switch (r) {
      case 'Admin': return 'مدير النظام';
      case 'HR': return 'موارد بشرية';
      case 'Manager': return 'مدير';
      default: return 'موظف';
    }
  }

  Future<void> _logout(BuildContext context) async {
    await TokenStorage.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: CustomScrollView(
        slivers: [
          // ─── Header ─────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.surface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(0xFF111827),
                      Color(0xFF0A0E1A),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 56,
                                    width: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.all(6),
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _greetingText(),
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _fullName.isNotEmpty ? _fullName : '...',
                                          style: AppTextStyles.headlineLarge,
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryGlow,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            _role,
                                            style: const TextStyle(
                                              fontFamily: 'Cairo',
                                              fontSize: 11,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Row(
                              children: [
                                _iconBtn(
                                  Icons.notifications_outlined,
                                  onTap: () {},
                                ),
                                const SizedBox(width: 8),
                                _iconBtn(
                                  Icons.logout_rounded,
                                  onTap: () => _logout(context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ─── المحتوى ─────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildQuickActions(context)
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 100.ms)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 24),
                _sectionTitle('نظرة عامة')
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideX(begin: 0.1, end: 0),
                const SizedBox(height: 12),
                _buildStatsGrid()
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 300.ms)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 24),
                _sectionTitle('روابط سريعة')
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .slideX(begin: 0.1, end: 0),
                const SizedBox(height: 12),
                _buildQuickLinks(context)
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 500.ms)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final parent = context.findAncestorStateOfType<_HomeScreenState>();
    return Row(
      children: [
        _quickActionBtn(
          icon: Icons.fingerprint_rounded,
          label: 'تسجيل الحضور',
          color: AppColors.success,
          onTap: () => parent?.setState(() => parent._currentIndex = 1),
        ),
        const SizedBox(width: 12),
        _quickActionBtn(
          icon: Icons.event_available_rounded,
          label: 'طلب إجازة',
          color: AppColors.primary,
          onTap: () => parent?.setState(() => parent._currentIndex = 2),
        ),
        const SizedBox(width: 12),
        _quickActionBtn(
          icon: Icons.inbox_rounded,
          label: 'طلب جديد',
          color: AppColors.accent,
          onTap: () => parent?.setState(() => parent._currentIndex = 4),
        ),
      ],
    );
  }

  Widget _quickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    if (_loadingStats) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _statCard(
          title: 'رصيد الإجازات',
          value: _stats != null ? _stats!.leaveBalance.toStringAsFixed(1).replaceAll('.0', '') : '—',
          icon: Icons.beach_access_rounded,
          color: AppColors.primary,
          subtitle: 'يوم متبقي',
        ),
        _statCard(
          title: 'حضوري هذا الشهر',
          value: _stats != null ? _stats!.monthAttendanceCount.toString() : '—',
          icon: Icons.calendar_today_rounded,
          color: AppColors.success,
          subtitle: 'يوم',
        ),
        _statCard(
          title: 'الطلبات المعلقة',
          value: _stats != null ? _stats!.pendingRequestsCount.toString() : '—',
          icon: Icons.pending_actions_rounded,
          color: AppColors.warning,
          subtitle: 'طلب',
        ),
        _statCard(
          title: 'آخر راتب',
          value: _stats != null ? _stats!.lastSalary.toStringAsFixed(2).replaceAll('.00', '') : '—',
          icon: Icons.account_balance_wallet_rounded,
          color: AppColors.accent,
          subtitle: 'ر.س',
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTextStyles.bodySmall),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(subtitle, style: AppTextStyles.caption),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    final parent = context.findAncestorStateOfType<_HomeScreenState>();
    final links = [
      {'label': 'صندوق الاعتمادات', 'icon': Icons.check_circle_outline_rounded, 'route': '/approvals', 'isManagerOnly': true},
      {'label': 'تقييم الأداء', 'icon': Icons.star_border_rounded, 'route': '/appraisals', 'isManagerOnly': false},
      {'label': 'سجل الحضور والانصراف', 'icon': Icons.history_rounded, 'index': 1, 'isManagerOnly': false},
      {'label': 'طلبات الإجازة', 'icon': Icons.event_note_rounded, 'index': 2, 'isManagerOnly': false},
      {'label': 'كشوف الرواتب', 'icon': Icons.description_rounded, 'index': 3, 'isManagerOnly': false},
      {'label': 'الطلبات العامة', 'icon': Icons.folder_open_rounded, 'index': 4, 'isManagerOnly': false},
    ];

    // Filter out manager-only links if the user is not a manager or HR
    final visibleLinks = links.where((link) {
      if (link['isManagerOnly'] == true) {
        return _role == 'مدير' || _role == 'موارد بشرية' || _role == 'مدير النظام';
      }
      return true;
    }).toList();

    return Column(
      children: visibleLinks.map((link) {
        return GestureDetector(
          onTap: () {
            if (link.containsKey('index')) {
              parent?.setState(() => parent._currentIndex = link['index'] as int);
            } else if (link.containsKey('route')) {
              // Push the new route
              if (link['route'] == '/approvals') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ApprovalsScreen()));
              } else if (link['route'] == '/appraisals') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AppraisalsScreen()));
              }
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGlow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    link['icon'] as IconData,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    link['label'] as String,
                    style: AppTextStyles.titleMedium,
                  ),
                ),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textHint,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(title, style: AppTextStyles.titleLarge),
      ],
    );
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير،';
    if (hour < 17) return 'مساء الخير،';
    return 'مساء النور،';
  }
}
