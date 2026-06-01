import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/api_service.dart';
import '../../models/request_model.dart';
import '../../models/leave_model.dart';
import 'dart:convert';
import 'dart:typed_data';

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  late TabController _tabController;

  List<RequestModel> _requests = [];
  List<LeaveModel> _leaves = [];
  bool _loading = true;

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

    // Fetch pending requests (status = 0) and pending leaves (status = 0)
    final results = await Future.wait([
      _api.get('${ApiConstants.allRequests}?status=0'),
      _api.get('${ApiConstants.allLeaves}?status=0'),
    ]);

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (results[0].success && results[0].data is List) {
        _requests = (results[0].data as List)
            .map((e) => RequestModel.fromJson(e))
            .toList();
      }
      if (results[1].success && results[1].data is List) {
        _leaves = (results[1].data as List)
            .map((e) => LeaveModel.fromJson(e))
            .toList();
      }
    });
  }

  Future<void> _handleApproval(bool isRequest, int id, bool isApprove, int currentStage) async {
    setState(() => _loading = true);
    final endpoint = isRequest 
        ? (isApprove ? ApiConstants.approveRequest(id) : ApiConstants.rejectRequest(id))
        : (isApprove ? ApiConstants.approveLeave(id) : ApiConstants.rejectLeave(id));

    Map<String, dynamic> body = {};
    if (isApprove) {
      if (currentStage == 1) {
        body['approvalStage'] = 2; // Move to HR stage
      } else {
        body['status'] = 1; // Approved
      }
    } else {
      body['status'] = 2; // Rejected
    }

    final res = await _api.put(endpoint, body);
    
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success ? 'تمت العملية بنجاح' : (res.message ?? 'حدث خطأ'),
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: res.success ? AppColors.success : AppColors.error,
      ),
    );

    _loadData();
  }

  void _viewAttachment(String url) {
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text('صندوق الموافقات', style: AppTextStyles.titleLarge),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: 'الطلبات الإدارية (${_requests.length})'),
              Tab(text: 'الإجازات (${_leaves.length})'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildRequestsTab(),
                  _buildLeavesTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildRequestsTab() {
    if (_requests.isEmpty) {
      return _buildEmptyState('لا توجد طلبات إدارية معلقة');
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        itemBuilder: (_, i) => _buildRequestCard(_requests[i])
            .animate().fadeIn(delay: (i * 50).ms, duration: 400.ms).slideX(begin: 0.1, end: 0),
      ),
    );
  }

  Widget _buildLeavesTab() {
    if (_leaves.isEmpty) {
      return _buildEmptyState('لا توجد طلبات إجازة معلقة');
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _leaves.length,
        itemBuilder: (_, i) => _buildLeaveCard(_leaves[i])
            .animate().fadeIn(delay: (i * 50).ms, duration: 400.ms).slideX(begin: 0.1, end: 0),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text(msg, style: AppTextStyles.bodyMedium),
        ],
      ).animate().fadeIn(),
    );
  }

  Widget _buildRequestCard(RequestModel req) {
    final stageText = req.approvalStage == 1 ? 'مدير مباشر' : 'الموارد البشرية';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Expanded(child: Text(req.requestType, style: AppTextStyles.titleMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('مرحلة: $stageText', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text(req.employeeName ?? 'موظف', style: AppTextStyles.bodySmall),
              const SizedBox(width: 16),
              const Icon(Icons.schedule, size: 14, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text(DateFormat('d MMM yyyy', 'ar').format(req.createdAt), style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 12),
          Text(req.description, style: AppTextStyles.bodyMedium),
          
          if (req.attachmentUrl != null && req.attachmentUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _viewAttachment(req.attachmentUrl!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    const Text('عرض المرفق', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _buildActionButtons(true, req.id, req.approvalStage),
        ],
      ),
    );
  }

  Widget _buildLeaveCard(LeaveModel leave) {
    final stageText = leave.approvalStage == 1 ? 'مدير مباشر' : 'الموارد البشرية';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Expanded(child: Text(leave.leaveTypeName, style: AppTextStyles.titleMedium)),

              Container(

                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

                decoration: BoxDecoration(

                  color: AppColors.primary.withOpacity(0.1),

                  borderRadius: BorderRadius.circular(8),

                ),

                child: Text('مرحلة: $stageText', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),

              ),

            ],

          ),

          const SizedBox(height: 8),

          Row(

            children: [

              const Icon(Icons.person_outline, size: 14, color: AppColors.textHint),

              const SizedBox(width: 6),

              Text(leave.employeeName ?? 'موظف', style: AppTextStyles.bodySmall),

            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: AppColors.textHint),
              const SizedBox(width: 6),
              Text('${DateFormat('d MMM', 'ar').format(leave.startDate)} — ${DateFormat('d MMM', 'ar').format(leave.endDate)}', style: AppTextStyles.caption),
              const Spacer(),
              Text('${leave.daysCount} أيام', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
          if (leave.reason.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(leave.reason, style: AppTextStyles.bodyMedium),
          ],
          if (leave.attachmentUrl != null && leave.attachmentUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _viewAttachment(leave.attachmentUrl!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    const Text('عرض المرفق', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _buildActionButtons(false, leave.id, leave.approvalStage),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isRequest, int id, int stage) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _handleApproval(isRequest, id, false, stage),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('رفض', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _handleApproval(isRequest, id, true, stage),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('موافقة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }
}
