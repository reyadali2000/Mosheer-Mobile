import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/api_service.dart';
import '../../models/leave_model.dart';

class LeavesScreen extends StatefulWidget {
  const LeavesScreen({super.key});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  List<LeaveModel> _leaves = [];
  List<LeaveTypeModel> _types = [];
  int _balance = 0;
  bool _loading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      _api.get(ApiConstants.myLeaves),
      _api.get(ApiConstants.leaveBalance),
      _api.get(ApiConstants.leaveTypes),
    ]);

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (results[0].success && results[0].data is List) {
        _leaves = (results[0].data as List)
            .map((e) => LeaveModel.fromJson(e))
            .toList();
      }
      if (results[1].success && results[1].data != null) {
        _balance = results[1].data['balance'] ?? 0;
      }
      if (results[2].success && results[2].data is List) {
        _types = (results[2].data as List)
            .map((e) => LeaveTypeModel.fromJson(e))
            .toList();
      }
    });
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
          title: const Text('الإجازات', style: AppTextStyles.titleLarge),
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
              Tab(text: 'طلباتي'),
              Tab(text: 'طلب جديد'),
            ],
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildMyLeavesTab(),
                  _buildNewLeaveTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildMyLeavesTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          // ─── بطاقة الرصيد ─────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildBalanceCard()
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
            ),
          ),
          // ─── قائمة الطلبات ────────────────────────────
          _leaves.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.beach_access_rounded,
                            size: 64, color: AppColors.textHint),
                        const SizedBox(height: 16),
                        const Text('لا توجد طلبات إجازة',
                            style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => _tabController.animateTo(1),
                          child: const Text('اطلب إجازة الآن',
                              style: AppTextStyles.labelLarge),
                        ),
                      ],
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _leaveCard(_leaves[i])
                          .animate()
                          .fadeIn(delay: (i * 50).ms, duration: 400.ms)
                          .slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
                      childCount: _leaves.length,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2540), Color(0xFF111827)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryGlow,
            ),
            child: const Icon(Icons.beach_access_rounded,
                color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('رصيد الإجازات المتبقي',
                  style: AppTextStyles.bodySmall),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$_balance',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 6, right: 6),
                    child: Text('يوم', style: AppTextStyles.bodyMedium),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _leaveCard(LeaveModel leave) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(leave.leaveTypeName, style: AppTextStyles.titleMedium),
              _statusBadge(leave.status, leave.statusLabel),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 14, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text(
                '${DateFormat('d MMM', 'ar').format(leave.startDate)} — ${DateFormat('d MMM yyyy', 'ar').format(leave.endDate)}',
                style: AppTextStyles.bodySmall,
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryGlow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${leave.daysCount} أيام',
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
          if (leave.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              leave.reason,
              style: AppTextStyles.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (leave.attachmentUrl != null && leave.attachmentUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _viewAttachment(context, leave.attachmentUrl!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    const Text('عرض المرفق', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _viewAttachment(BuildContext context, String url) {
    if (url.startsWith('data:image')) {
      final base64Str = url.split(',').last;
      final Uint8List bytes = base64Decode(base64Str);
      showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('صيغة المرفق غير مدعومة للعرض المباشر', style: TextStyle(fontFamily: 'Cairo'))),
      );
    }
  }

  Widget _statusBadge(int status, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.statusBgColor(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.statusColor(status),
        ),
      ),
    );
  }

  Widget _buildNewLeaveTab() {
    return _CreateLeaveSheet(
      types: _types,
      onSubmitted: () {
        _loadData();
        _tabController.animateTo(0);
      },
      embedded: true,
    );
  }
}

// ─── نموذج إنشاء الإجازة ───────────────────────────────────────
class _CreateLeaveSheet extends StatefulWidget {
  final List<LeaveTypeModel> types;
  final VoidCallback onSubmitted;
  final bool embedded;

  const _CreateLeaveSheet({
    required this.types,
    required this.onSubmitted,
    this.embedded = false,
  });

  @override
  State<_CreateLeaveSheet> createState() => _CreateLeaveSheetState();
}

class _CreateLeaveSheetState extends State<_CreateLeaveSheet> {
  final _api = ApiService();
  final _reasonCtrl = TextEditingController();
  LeaveTypeModel? _selectedType;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _base64Attachment;
  String? _attachmentName;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.types.isNotEmpty) _selectedType = widget.types.first;
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) _endDate = null;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _pickAttachment() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final base64String = base64Encode(bytes);
      final mimeType = pickedFile.name.toLowerCase().endsWith('png') ? 'image/png' : 'image/jpeg';
      setState(() {
        _base64Attachment = 'data:$mimeType;base64,$base64String';
        _attachmentName = pickedFile.name;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedType == null || _startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أكمل جميع الحقول', style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    final res = await _api.post(ApiConstants.createLeave, {
      'leaveTypeId': _selectedType!.id,
      'startDate': _startDate!.toIso8601String(),
      'endDate': _endDate!.toIso8601String(),
      'reason': _reasonCtrl.text,
      if (_base64Attachment != null) 'attachmentUrl': _base64Attachment,
    });

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success
              ? (res.data is Map ? res.data['message'] ?? 'تم إرسال الطلب' : 'تم إرسال الطلب')
              : res.message ?? 'حدث خطأ',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: res.success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    if (res.success) widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final content = Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, widget.embedded ? 20 : 10, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.embedded) ...[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('طلب إجازة جديد',
                  style: AppTextStyles.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
            ],

            // نوع الإجازة
            const Text('نوع الإجازة', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            _dropdownField(),
            const SizedBox(height: 16),

            // تاريخ البداية
            const Text('تاريخ البداية', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            _datePicker(
              value: _startDate,
              hint: 'اختر تاريخ البداية',
              onTap: () => _pickDate(true),
            ),
            const SizedBox(height: 16),

            // تاريخ النهاية
            const Text('تاريخ النهاية', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            _datePicker(
              value: _endDate,
              hint: 'اختر تاريخ النهاية',
              onTap: () => _pickDate(false),
            ),
            const SizedBox(height: 16),

            // السبب
            const Text('السبب', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reasonCtrl,
              maxLines: 3,
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                hintText: 'اكتب سبب الإجازة...',
                hintStyle:
                    AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // المرفقات
            const Text('المرفقات (اختياري)', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickAttachment,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      _attachmentName != null ? Icons.image_rounded : Icons.cloud_upload_rounded, 
                      size: 20, 
                      color: _attachmentName != null ? AppColors.primary : AppColors.textHint
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _attachmentName ?? 'إرفاق صورة أو مستند',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: _attachmentName != null ? AppColors.textPrimary : AppColors.textHint
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : const Text('إرسال الطلب',
                        style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
              ),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
      ),
    );

    return widget.embedded
        ? content
        : content;
  }

  Widget _dropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<LeaveTypeModel>(
          value: _selectedType,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          style: AppTextStyles.bodyLarge,
          items: widget.types
              .map((t) => DropdownMenuItem(
                    value: t,
                    child: Text(t.name,
                        style: AppTextStyles.bodyLarge),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _selectedType = v),
        ),
      ),
    );
  }

  Widget _datePicker({
    required DateTime? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 18, color: AppColors.textHint),
            const SizedBox(width: 10),
            Text(
              value != null
                  ? DateFormat('d MMMM yyyy', 'ar').format(value)
                  : hint,
              style: value != null
                  ? AppTextStyles.bodyLarge
                  : AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
