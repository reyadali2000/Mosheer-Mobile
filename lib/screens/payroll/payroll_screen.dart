import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/api_service.dart';
import '../../models/payroll_model.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  final _api = ApiService();
  List<PayrollModel> _payrolls = [];
  bool _loading = true;
  PayrollModel? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _api.get(ApiConstants.myPayrolls);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data is List) {
        _payrolls = (res.data as List)
            .map((e) => PayrollModel.fromJson(e))
            .toList();
        if (_payrolls.isNotEmpty) _selected = _payrolls.first;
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
          title: const Text('كشوف الرواتب', style: AppTextStyles.titleLarge),
          centerTitle: true,
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary))
            : _payrolls.isEmpty
                ? _emptyState()
                : RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primary,
                    child: Column(
                      children: [
                        // ─── قائمة الأشهر ────────────────
                        SizedBox(
                          height: 70,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            itemCount: _payrolls.length,
                            itemBuilder: (_, i) =>
                                _monthChip(_payrolls[i])
                                    .animate()
                                    .fadeIn(delay: (i * 50).ms, duration: 400.ms)
                                    .slideX(begin: 0.1, end: 0, curve: Curves.easeOut),
                          ),
                        ),
                        // ─── تفاصيل الكشف ────────────────
                        if (_selected != null)
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              child: _buildPayrollDetail(_selected!),
                            ),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _monthChip(PayrollModel p) {
    final isSelected = _selected?.id == p.id;
    return GestureDetector(
      onTap: () => setState(() => _selected = p),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        child: Text(
          '${p.monthName} ${p.year}',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildPayrollDetail(PayrollModel p) {
    return Column(
      children: [
        // بطاقة الراتب الصافي
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF1A2B45), Color(0xFF111827)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              const Text('الراتب الصافي', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 8),
              Text(
                '${p.netSalary.toStringAsFixed(0)} ر.س',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${p.monthName} ${p.year}',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
        const SizedBox(height: 16),

        // تفاصيل المكونات
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تفاصيل الراتب', style: AppTextStyles.titleMedium),
              const SizedBox(height: 16),
              _salaryRow('الراتب الأساسي', p.basicSalary, AppColors.textPrimary),
              _divider(),
              _salaryRow('البدلات', p.allowances, AppColors.success),
              _divider(),
              _salaryRow('الخصومات', -p.deductions, AppColors.error),
              _divider(),
              _salaryRow('الراتب الصافي', p.netSalary, AppColors.primary,
                  bold: true),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),

        if (p.notes != null && p.notes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withOpacity(0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.info, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(p.notes!,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.info)),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
        ],
      ],
    );
  }

  Widget _salaryRow(String label, double amount, Color color,
      {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? AppTextStyles.titleMedium
                : AppTextStyles.bodyMedium.copyWith(fontSize: 14),
          ),
          Text(
            '${amount >= 0 ? '' : ''}${amount.toStringAsFixed(0)} ر.س',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(color: AppColors.divider, height: 1);
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long_rounded,
              size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          const Text('لا توجد كشوف رواتب', style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
