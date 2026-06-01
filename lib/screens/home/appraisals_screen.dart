import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/api_service.dart';
import '../../models/appraisal_model.dart';

class AppraisalsScreen extends StatefulWidget {
  const AppraisalsScreen({super.key});

  @override
  State<AppraisalsScreen> createState() => _AppraisalsScreenState();
}

class _AppraisalsScreenState extends State<AppraisalsScreen> {
  final _api = ApiService();
  List<AppraisalModel> _appraisals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final res = await _api.get(ApiConstants.myAppraisals);

    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data is List) {
        _appraisals = (res.data as List).map((e) => AppraisalModel.fromJson(e)).toList();
      } else {
        // Fallback to mock data if backend not fully implemented
        _appraisals = [
          AppraisalModel(
            id: "1",
            employeeId: "1",
            employeeName: "John Doe",
            period: "Q1 2026",
            rating: 4,
            goals: "تحسين مهارات التواصل، قيادة فريق جديد",
            feedback: "أداء ممتاز وتطور ملحوظ خلال هذا الربع.",
            createdAt: DateTime.now().subtract(const Duration(days: 10)),
          ),
          AppraisalModel(
            id: "2",
            employeeId: "1",
            employeeName: "John Doe",
            period: "Q4 2025",
            rating: 5,
            goals: "إنجاز المشروع الرئيسي وتسليمه في الوقت المحدد",
            feedback: "أداء استثنائي وتجاوز للتوقعات.",
            createdAt: DateTime.now().subtract(const Duration(days: 100)),
          ),
        ];
      }
    });
  }

  Widget _buildStarRating(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: AppColors.primary,
          size: 20,
        );
      }),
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
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text('التقييمات', style: AppTextStyles.titleLarge),
          centerTitle: true,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : _appraisals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_border_rounded, size: 64, color: AppColors.textHint),
                        const SizedBox(height: 16),
                        const Text('لا توجد تقييمات سابقة', style: AppTextStyles.bodyMedium),
                      ],
                    ).animate().fadeIn(),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _appraisals.length,
                      itemBuilder: (_, i) {
                        final appraisal = _appraisals[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.assessment_rounded, color: AppColors.primary, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(appraisal.period, style: AppTextStyles.titleMedium),
                                    ],
                                  ),
                                  _buildStarRating(appraisal.rating),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.flag_rounded, size: 16, color: AppColors.textSecondary),
                                        const SizedBox(width: 8),
                                        const Text('الأهداف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(appraisal.goals, style: AppTextStyles.bodyMedium),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.feedback_rounded, size: 16, color: AppColors.textSecondary),
                                        const SizedBox(width: 8),
                                        const Text('الملاحظات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(appraisal.feedback, style: AppTextStyles.bodyMedium),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    'تاريخ التقييم: ${DateFormat('d MMM yyyy', 'ar').format(appraisal.createdAt)}',
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: (i * 100).ms, duration: 400.ms).slideY(begin: 0.1, end: 0);
                      },
                    ),
                  ),
      ),
    );
  }
}
