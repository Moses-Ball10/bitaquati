import 'package:flutter/material.dart';

/// Soft blue color palette for بطاقاتي
class AppColors {
  AppColors._();

  // ── Primary Blues ──
  static const Color primary = Color(0xFF5B8DBF);
  static const Color primaryLight = Color(0xFF8EC5FC);
  static const Color primaryDark = Color(0xFF3A6B9F);
  static const Color primaryContainer = Color(0xFFD6E8F7);
  static const Color primaryContainerDark = Color(0xFF1E3A5F);

  // ── Backgrounds ──
  static const Color backgroundLight = Color(0xFFF4F8FB);
  static const Color backgroundDark = Color(0xFF0F1923);

  // ── Surfaces ──
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A2632);
  static const Color cardSurfaceDark = Color(0xFF1F2E3D);

  // ── Text ──
  static const Color textPrimaryLight = Color(0xFF1A2632);
  static const Color textSecondaryLight = Color(0xFF5A6B7D);
  static const Color textPrimaryDark = Color(0xFFE8F0F8);
  static const Color textSecondaryDark = Color(0xFF8899AA);

  // ── Semantic ──
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF5350);

  // ── Progress Bar Gradient ──
  static const List<Color> progressGradient = [
    Color(0xFF8EC5FC),
    Color(0xFF5B8DBF),
  ];

  static const List<Color> progressGradientDark = [
    Color(0xFF5B8DBF),
    Color(0xFF8EC5FC),
  ];

  // ── Category Default Colors ──
  static const List<Color> categoryColors = [
    Color(0xFF5B8DBF),
    Color(0xFF6B9FCC),
    Color(0xFF4ECDC4),
    Color(0xFFFF6B6B),
    Color(0xFFFFA07A),
    Color(0xFF98D8C8),
    Color(0xFFF7DC6F),
    Color(0xFFBB8FCE),
    Color(0xFF85C1E9),
    Color(0xFF73C6B6),
    Color(0xFFE59866),
    Color(0xFFAEB6BF),
  ];
}
