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
import '../../models/request_model.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  List<RequestModel> _requests = [];
  bool _loading = true;
  late TabController _tabController;

  int? _filterStatus;
  int? _filterTypeId;
  DateTime? _filterFromDate;
  DateTime? _filterToDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    List<String> queryParams = [];
    if (_filterStatus != null) queryParams.add('status=$_filterStatus');
    if (_filterTypeId != null) queryParams.add('requestTypeId=$_filterTypeId');
    if (_filterFromDate != null) queryParams.add('fromDate=${_filterFromDate!.toIso8601String()}');
    if (_filterToDate != null) queryParams.add('toDate=${_filterToDate!.toIso8601String()}');
    
    String url = ApiConstants.myRequests;
    if (queryParams.isNotEmpty) {
      url += '?${queryParams.join('&')}';
    }

    final res = await _api.get(url);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data is List) {
        _requests = (res.data as List)
            .map((e) => RequestModel.fromJson(e))
            .toList();
      }
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _FilterBottomSheet(
        initialStatus: _filterStatus,
        initialTypeId: _filterTypeId,
        initialFromDate: _filterFromDate,
        initialToDate: _filterToDate,
        onApply: (status, typeId, fromDate, toDate) {
          setState(() {
            _filterStatus = status;
            _filterTypeId = typeId;
            _filterFromDate = fromDate;
            _filterToDate = toDate;
          });
          _load();
        },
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
          title: const Text('الطلبات', style: AppTextStyles.titleLarge),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(
                _filterStatus != null || _filterTypeId != null || _filterFromDate != null 
                    ? Icons.filter_alt 
                    : Icons.filter_alt_outlined, 
                color: AppColors.primary
              ),
              onPressed: _showFilterBottomSheet,
            ),
          ],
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
                  _buildMyRequestsTab(),
                  _buildNewRequestTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildMyRequestsTab() {
    if (_requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_rounded,
                size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text('لا توجد طلبات', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _tabController.animateTo(1),
              child: const Text('أنشئ طلبًا جديدًا',
                  style: AppTextStyles.labelLarge),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _requests.length,
        itemBuilder: (_, i) => _requestCard(_requests[i])
            .animate()
            .fadeIn(delay: (i * 50).ms, duration: 400.ms)
            .slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
      ),
    );
  }

  Widget _requestCard(RequestModel req) {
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
              Expanded(
                child: Text(
                  req.requestType,
                  style: AppTextStyles.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _statusBadge(req.status, req.statusLabel),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            req.description,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 13, color: AppColors.textHint),
              const SizedBox(width: 4),
              Text(
                DateFormat('d MMM yyyy', 'ar').format(req.createdAt),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          if (req.responseNote != null && req.responseNote!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_outlined,
                      size: 14, color: AppColors.textHint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(req.responseNote!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
          if (req.attachmentUrl != null && req.attachmentUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _viewAttachment(context, req.attachmentUrl!),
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

  Widget _buildNewRequestTab() {
    return _NewRequestForm(
      onSubmitted: () {
        _load();
        _tabController.animateTo(0);
      },
    );
  }
}

// ─── نموذج الطلب الجديد ───────────────────────────────────────
class _NewRequestForm extends StatefulWidget {
  final VoidCallback onSubmitted;

  const _NewRequestForm({required this.onSubmitted});

  @override
  State<_NewRequestForm> createState() => _NewRequestFormState();
}

class _NewRequestFormState extends State<_NewRequestForm> {
  final _api = ApiService();
  final _descCtrl = TextEditingController();
  List<RequestTypeModel> _types = [];
  RequestTypeModel? _selectedType;
  String? _base64Attachment;
  String? _attachmentName;
  bool _loading = false;
  bool _loadingTypes = true;

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    final res = await _api.get(ApiConstants.requestTypes);
    if (!mounted) return;
    setState(() {
      _loadingTypes = false;
      if (res.success && res.data is Map && res.data['data'] is List) {
        _types = (res.data['data'] as List).map((e) => RequestTypeModel.fromJson(e)).toList();
      } else {
        // Fallback if API is not yet ready
        _types = [
          RequestTypeModel(id: 1, name: 'تأجيل دوام'),
          RequestTypeModel(id: 2, name: 'تعديل بيانات شخصية'),
          RequestTypeModel(id: 3, name: 'شهادة راتب'),
          RequestTypeModel(id: 4, name: 'خطاب تعريفي'),
          RequestTypeModel(id: 5, name: 'تسوية مالية'),
          RequestTypeModel(id: 6, name: 'اعتراض على الحضور'),
          RequestTypeModel(id: 7, name: 'أخرى'),
        ];
      }
      if (_types.isNotEmpty) _selectedType = _types.first;
    });
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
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
    if (_descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل تفاصيل الطلب',
              style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _loading = true);
    final res = await _api.post(ApiConstants.createRequest, {
      'requestTypeId': _selectedType?.id,
      'title': _selectedType?.name ?? 'طلب جديد',
      'description': _descCtrl.text.trim(),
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

    if (res.success) {
      _descCtrl.clear();
      widget.onSubmitted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text('نوع الطلب', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            _loadingTypes
                ? const Center(child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                  ))
                : Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RequestTypeModel>(
                  value: _selectedType,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  style: AppTextStyles.bodyLarge,
                  items: _types
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.name, style: AppTextStyles.bodyLarge),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedType = v),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('تفاصيل الطلب', style: AppTextStyles.bodyMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 5,
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                hintText: 'اشرح طلبك بالتفصيل...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textHint),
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
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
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
          ],
        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
      ),
    );
  }
}

// ─── نافذة الفلاتر ──────────────────────────────────────────
class _FilterBottomSheet extends StatefulWidget {
  final int? initialStatus;
  final int? initialTypeId;
  final DateTime? initialFromDate;
  final DateTime? initialToDate;
  final Function(int? status, int? typeId, DateTime? fromDate, DateTime? toDate) onApply;

  const _FilterBottomSheet({
    this.initialStatus,
    this.initialTypeId,
    this.initialFromDate,
    this.initialToDate,
    required this.onApply,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  final _api = ApiService();
  int? _status;
  int? _typeId;
  DateTime? _fromDate;
  DateTime? _toDate;
  List<RequestTypeModel> _types = [];
  bool _loadingTypes = true;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _typeId = widget.initialTypeId;
    _fromDate = widget.initialFromDate;
    _toDate = widget.initialToDate;
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    final res = await _api.get(ApiConstants.requestTypes);
    if (!mounted) return;
    setState(() {
      _loadingTypes = false;
      if (res.success && res.data is Map && res.data['data'] is List) {
        _types = (res.data['data'] as List).map((e) => RequestTypeModel.fromJson(e)).toList();
      } else {
        _types = [
          RequestTypeModel(id: 1, name: 'تأجيل دوام'),
          RequestTypeModel(id: 2, name: 'تعديل بيانات شخصية'),
          RequestTypeModel(id: 3, name: 'شهادة راتب'),
          RequestTypeModel(id: 4, name: 'خطاب تعريفي'),
          RequestTypeModel(id: 5, name: 'تسوية مالية'),
          RequestTypeModel(id: 6, name: 'اعتراض على الحضور'),
          RequestTypeModel(id: 7, name: 'أخرى'),
        ];
      }
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _fromDate != null && _toDate != null
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : null,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('تصفية الطلبات', style: AppTextStyles.titleMedium),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),
            
            const Text('حالة الطلب', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildStatusChip('الكل', null),
                _buildStatusChip('قيد الانتظار', 0),
                _buildStatusChip('موافق عليه', 1),
                _buildStatusChip('مرفوض', 2),
              ],
            ),
            const SizedBox(height: 16),
            
            const Text('نوع الطلب', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            _loadingTypes
                ? const Align(alignment: Alignment.centerRight, child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int?>(
                        value: _typeId,
                        isExpanded: true,
                        dropdownColor: AppColors.surface,
                        hint: const Text('جميع الأنواع', style: AppTextStyles.bodyMedium),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('جميع الأنواع', style: AppTextStyles.bodyMedium),
                          ),
                          ..._types.map((t) => DropdownMenuItem<int?>(
                            value: t.id,
                            child: Text(t.name, style: AppTextStyles.bodyMedium),
                          )),
                        ],
                        onChanged: (v) => setState(() => _typeId = v),
                      ),
                    ),
                  ),
            const SizedBox(height: 16),
            
            const Text('تاريخ الطلب', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDateRange,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.date_range, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _fromDate != null && _toDate != null
                            ? '${DateFormat('yyyy/MM/dd').format(_fromDate!)} - ${DateFormat('yyyy/MM/dd').format(_toDate!)}'
                            : 'اختر نطاق التاريخ',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ),
                    if (_fromDate != null)
                      GestureDetector(
                        onTap: () => setState(() {
                          _fromDate = null;
                          _toDate = null;
                        }),
                        child: const Icon(Icons.clear, color: AppColors.textSecondary, size: 20),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _status = null;
                        _typeId = null;
                        _fromDate = null;
                        _toDate = null;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: const Text('إعادة ضبط', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(_status, _typeId, _fromDate, _toDate);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('تطبيق', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, int? value) {
    final isSelected = _status == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _status = value);
      },
      selectedColor: AppColors.primary.withOpacity(0.1),
      labelStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
      ),
      backgroundColor: AppColors.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      ),
    );
  }
}
