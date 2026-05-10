import 'package:flutter/material.dart';

/// Central color palette for the Task Manager App.
/// Uses a deep navy/purple dark-mode aesthetic.
class AppColors {
  AppColors._();

  // ─── Primary Palette ───────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);       // Vibrant indigo
  static const Color primaryDark = Color(0xFF4B44CC);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color accent = Color(0xFF00D4AA);        // Teal accent

  // ─── Background ────────────────────────────────────────────────
  static const Color background = Color(0xFF0F0F1A);    // Deep navy
  static const Color surface = Color(0xFF1A1A2E);       // Card surface
  static const Color surfaceLight = Color(0xFF252545);  // Elevated card

  // ─── Text ──────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFFAAA8CC);
  static const Color textHint = Color(0xFF6B699A);

  // ─── Status Colors ─────────────────────────────────────────────
  static const Color success = Color(0xFF00D4AA);
  static const Color error = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFFFB347);
  static const Color info = Color(0xFF74B9FF);

  // ─── Task Status ───────────────────────────────────────────────
  static const Color taskPending = Color(0xFFFFB347);
  static const Color taskCompleted = Color(0xFF00D4AA);
  static const Color taskOverdue = Color(0xFFFF6B6B);

  // ─── Gradient ──────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9D97FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF252545)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0F0F1A), Color(0xFF1A1A2E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Divider / Border ──────────────────────────────────────────
  static const Color divider = Color(0xFF2D2D50);
  static const Color border = Color(0xFF3D3D6B);
}
