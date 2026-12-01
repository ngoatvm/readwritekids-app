import 'package:flutter/material.dart';

/// ReadWrite Kids brand palette: friendly royal blue, teal, green, soft cream
/// and sky backgrounds, with yellow accents. Text colours meet WCAG AA contrast
/// on the surfaces they are used on.
class AppColors {
  const AppColors._();

  // ── Brand core ───────────────────────────────────────────────────────────
  static const Color blue = Color(0xFF1F4FD8); // primary buttons
  static const Color blueDeep = Color(0xFF14338F); // headings
  static const Color teal = Color(0xFF0E9F94);
  static const Color green = Color(0xFF2F9E5F); // success / progress
  static const Color yellow = Color(0xFFFFC933); // accents, highlights

  // ── Surfaces ─────────────────────────────────────────────────────────────
  static const Color cream = Color(0xFFFFF8E7);
  static const Color scaffold = Color(0xFFE6F4FF); // sky
  static const Color surface = Colors.white;
  static const Color greenLight = Color(0xFFEFFAF3);
  static const Color disabled = Color(0xFFB8C0D9);
  static const Color guide = Color(0xFFD6DCF0); // tracing guide dots

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF17224D);
  static const Color textSecondary = Color(0xFF4B5784);
  static const Color border = Color(0xFFB8C7EE);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color danger = Color(0xFFB3261E);

  // ── Effects ──────────────────────────────────────────────────────────────
  static const Color shadow = Color(0x2614338F);
}
