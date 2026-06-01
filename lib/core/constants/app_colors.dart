import 'package:flutter/material.dart';

class AppColors {
  // ─── الخلفيات ─────────────────────────────────────────
  static const Color background      = Color(0xFF0A0E1A);
  static const Color surface         = Color(0xFF111827);
  static const Color surfaceVariant  = Color(0xFF1C2537);
  static const Color cardBg          = Color(0xFF151E2D);

  // ─── الألوان الأساسية (Gold Accent) ──────────────────
  static const Color primary         = Color(0xFFD4A853);
  static const Color primaryLight    = Color(0xFFE8C170);
  static const Color primaryDark     = Color(0xFFB8882A);
  static const Color primaryGlow     = Color(0x33D4A853);

  // ─── الألوان الثانوية ─────────────────────────────────
  static const Color accent          = Color(0xFF2A6EBB);
  static const Color accentLight     = Color(0xFF4A8ED8);

  // ─── النصوص ───────────────────────────────────────────
  static const Color textPrimary     = Color(0xFFF0F4FF);
  static const Color textSecondary   = Color(0xFF8A9ABB);
  static const Color textHint        = Color(0xFF4A5568);

  // ─── الحالات ──────────────────────────────────────────
  static const Color success         = Color(0xFF22C55E);
  static const Color successBg       = Color(0x1A22C55E);
  static const Color warning         = Color(0xFFF59E0B);
  static const Color warningBg       = Color(0x1AF59E0B);
  static const Color error           = Color(0xFFEF4444);
  static const Color errorBg         = Color(0x1AEF4444);
  static const Color info            = Color(0xFF3B82F6);
  static const Color infoBg          = Color(0x1A3B82F6);

  // ─── الحدود والفواصل ──────────────────────────────────
  static const Color border          = Color(0xFF1E2D45);
  static const Color divider         = Color(0xFF1A2540);

  // حالات الطلبات والإجازات
  static Color statusColor(int status) {
    switch (status) {
      case 0: return warning;   // معلق
      case 1: return success;   // موافق
      case 2: return error;     // مرفوض
      default: return textSecondary;
    }
  }

  static Color statusBgColor(int status) {
    switch (status) {
      case 0: return warningBg;
      case 1: return successBg;
      case 2: return errorBg;
      default: return surfaceVariant;
    }
  }
}
