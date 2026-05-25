import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Brand
  static const Color primary = Color(0xFFE11D48);
  static const Color primaryDark = Color(0xFF9F1239);
  static const Color primaryLight = Color(0xFFFFE4E6);
  static const Color primaryMid = Color(0xFFFDA4AF);
  static const Color secondary = Color(0xFFFF6B35);
  static const Color accent = Color(0xFFFB7185);

  // Backgrounds
  static const Color background = Color(0xFFFFF7F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFF1F2);
  static const Color surfaceVariant = Color(0xFFFFF5F5);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFCBD5E1);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFDBEAFE);

  // Blood group palette
  static const Color bloodAPositive = Color(0xFFE11D48);
  static const Color bloodANegative = Color(0xFFBE123C);
  static const Color bloodBPositive = Color(0xFFF43F5E);
  static const Color bloodBNegative = Color(0xFFDB2777);
  static const Color bloodOPositive = Color(0xFFEF4444);
  static const Color bloodONegative = Color(0xFF9F1239);
  static const Color bloodABPositive = Color(0xFFF97316);
  static const Color bloodABNegative = Color(0xFFC2410C);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFF8FAFC);

  // Dark Mode
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkCard = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF475569);

  // Gradients
  static LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      );

  static LinearGradient get splashGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE11D48), Color(0xFF9F1239)],
      );

  static LinearGradient get cardGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
      );

  static LinearGradient get heroGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE11D48), Color(0xFFFF6B35)],
        stops: [0.0, 1.0],
      );
}
