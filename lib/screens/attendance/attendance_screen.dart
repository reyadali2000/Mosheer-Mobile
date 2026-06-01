import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:geolocator/geolocator.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/api_service.dart';
import '../../models/attendance_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  TodayStatusModel? _todayStatus;
  List<AttendanceModel> _history = [];
  bool _loadingStatus = true;
  bool _loadingHistory = true;
  bool _actionLoading = false;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTodayStatus();
    _loadHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTodayStatus() async {
    try {
      setState(() => _loadingStatus = true);
      final res = await _api.get(ApiConstants.todayStatus);
      if (mounted) {
        setState(() {
          _loadingStatus = false;
          if (res.success && res.data != null) {
            try {
              _todayStatus = TodayStatusModel.fromJson(res.data);
            } catch (e) {
              debugPrint('Error parsing today status: $e');
              _showSnack('خطأ في معالجة بيانات الحالة اليومية', false);
            }
          } else if (!res.success) {
            _showSnack(res.message ?? 'فشل تحميل الحالة اليومية', false);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStatus = false);
        _showSnack('حدث خطأ غير متوقع في جلب الحالة', false);
      }
    }
  }

  Future<void> _loadHistory() async {
    try {
      setState(() => _loadingHistory = true);
      final res = await _api.get(ApiConstants.myAttendance);
      if (mounted) {
        setState(() {
          _loadingHistory = false;
          if (res.success && res.data is List) {
            try {
              _history = (res.data as List)
                  .map((e) => AttendanceModel.fromJson(e))
                  .toList();
            } catch (e) {
              debugPrint('Error parsing attendance history: $e');
              _showSnack('خطأ في معالجة سجل الحضور', false);
            }
          } else if (!res.success) {
            _showSnack(res.message ?? 'فشل تحميل السجل', false);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingHistory = false);
        _showSnack('حدث خطأ غير متوقع في جلب السجل', false);
      }
    }
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack('يرجى تفعيل خدمة الموقع (GPS) في هاتفك', false);
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnack('تم رفض صلاحية الوصول للموقع. لا يمكنك تحضير الدوام بدونها.', false);
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnack('صلاحيات الموقع معطلة بالكامل. الرجاء تفعيلها من إعدادات الهاتف.', false);
      return null;
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _checkIn() async {
    setState(() => _actionLoading = true);
    
    final position = await _getCurrentLocation();
    if (position == null) {
      if (mounted) setState(() => _actionLoading = false);
      return;
    }

    final res = await _api.post(ApiConstants.checkIn, {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'notes': '',
    });
    if (mounted) {
      setState(() => _actionLoading = false);
      final msg = res.success
          ? (res.data is Map ? res.data['message'] ?? 'تم تسجيل الحضور بنجاح' : 'تم تسجيل الحضور بنجاح')
          : res.message ?? 'حدث خطأ';
      _showSnack(msg, res.success);
      if (res.success) {
        _loadTodayStatus();
        _loadHistory();
      }
    }
  }

  Future<void> _checkOut() async {
    setState(() => _actionLoading = true);
    
    final position = await _getCurrentLocation();
    if (position == null) {
      if (mounted) setState(() => _actionLoading = false);
      return;
    }

    final res = await _api.post(ApiConstants.checkOut, {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'notes': '',
    });
    if (mounted) {
      setState(() => _actionLoading = false);
      final msg = res.success
          ? (res.data is Map ? res.data['message'] ?? 'تم تسجيل الانصراف بنجاح' : 'تم تسجيل الانصراف بنجاح')
          : res.message ?? 'حدث خطأ';
      _showSnack(msg, res.success);
      if (res.success) {
        _loadTodayStatus();
        _loadHistory();
      }
    }
  }

  void _showSnack(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: const Text('الحضور والانصراف',
              style: AppTextStyles.titleLarge),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: const TextStyle(
                fontFamily: 'Cairo', fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'اليوم'),
              Tab(text: 'سجل الحضور'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildTodayTab(),
            _buildHistoryTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayTab() {
    if (_loadingStatus) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }

    final status = _todayStatus;
    final canCheckIn = status == null || !status.isCheckedIn;
    final canCheckOut = status != null && status.isCheckedIn && !status.isCheckedOut;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // ─── تاريخ اليوم ───────────────────────────
          Text(
            DateFormat('EEEE، d MMMM yyyy', 'ar').format(DateTime.now()),
            style: AppTextStyles.bodyMedium,
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.2, end: 0),
          const SizedBox(height: 32),

          // ─── بطاقة الحالة ──────────────────────────
          _buildStatusCard(status)
              .animate()
              .fadeIn(delay: 200.ms, duration: 600.ms)
              .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
          const SizedBox(height: 32),

          // ─── زر الحضور / الانصراف ──────────────────
          if (canCheckIn)
            _bigActionButton(
              label: 'تسجيل الحضور',
              icon: Icons.login_rounded,
              color: AppColors.success,
              onTap: _actionLoading ? null : _checkIn,
              isLoading: _actionLoading,
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack)
          else if (canCheckOut)
            _bigActionButton(
              label: 'تسجيل الانصراف',
              icon: Icons.logout_rounded,
              color: AppColors.error,
              onTap: _actionLoading ? null : _checkOut,
              isLoading: _actionLoading,
            )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack)
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success),
                  const SizedBox(width: 10),
                  Text(
                    'اكتمل يوم عملك اليوم',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.success),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 400.ms)
                .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildStatusCard(TodayStatusModel? status) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _timeInfo(
                label: 'وقت الحضور',
                time: status?.checkInTime != null
                    ? DateFormat('hh:mm a').format(status!.checkInTime!)
                    : '—:——',
                icon: Icons.login_rounded,
                color: AppColors.success,
              ),
              Container(width: 1, height: 60, color: AppColors.border),
              _timeInfo(
                label: 'وقت الانصراف',
                time: status?.checkOutTime != null
                    ? DateFormat('hh:mm a').format(status!.checkOutTime!)
                    : '—:——',
                icon: Icons.logout_rounded,
                color: AppColors.error,
              ),
            ],
          ),
          if (status?.lateMinutes != null && status!.lateMinutes! > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'تأخير: ${status.lateMinutes} دقيقة',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.warning),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _timeInfo({
    required String label,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(time,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            )),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }

  Widget _bigActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.25),
              color.withOpacity(0.05),
            ],
          ),
          border: Border.all(color: color.withOpacity(0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.25),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: isLoading
            ? CircularProgressIndicator(color: color)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 52),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_loadingHistory) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_history.isEmpty) {
      return _emptyState('لا يوجد سجل حضور', Icons.history_rounded);
    }
    return RefreshIndicator(
      onRefresh: _loadHistory,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _history.length,
        itemBuilder: (context, i) => _attendanceCard(_history[i])
            .animate()
            .fadeIn(delay: (i * 50).ms, duration: 400.ms)
            .slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
      ),
    );
  }

  Widget _attendanceCard(AttendanceModel att) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryGlow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${att.date.day}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE، d MMMM', 'ar').format(att.date),
                  style: AppTextStyles.bodyLarge,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _timeChip(
                        Icons.login_rounded,
                        att.checkInTime != null
                            ? DateFormat('hh:mm a').format(att.checkInTime!)
                            : '—',
                        AppColors.success),
                    const SizedBox(width: 8),
                    _timeChip(
                        Icons.logout_rounded,
                        att.checkOutTime != null
                            ? DateFormat('hh:mm a').format(att.checkOutTime!)
                            : '—',
                        AppColors.error),
                  ],
                ),
              ],
            ),
          ),
          if (att.status != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: att.status == 'حاضر'
                    ? AppColors.successBg
                    : AppColors.warningBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                att.status!,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: att.status == 'حاضر'
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _timeChip(IconData icon, String time, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 3),
        Text(time, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _emptyState(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text(msg, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
