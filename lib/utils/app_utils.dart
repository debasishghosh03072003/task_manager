import 'package:flutter/material.dart';
import 'app_constants.dart';

/// Utility helpers used across the app.
class AppUtils {
  AppUtils._();

  // ─── Form Validators ───────────────────────────────────────────

  /// Validates an email field.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.validEmailRequired;
    }
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) {
      return AppConstants.validEmailInvalid;
    }
    return null;
  }

  /// Validates a password field.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppConstants.validPasswordRequired;
    }
    if (value.length < 6) {
      return AppConstants.validPasswordLength;
    }
    return null;
  }

  /// Validates a confirm-password field against the original.
  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return AppConstants.validPasswordRequired;
    }
    if (value != original) {
      return AppConstants.validPasswordMatch;
    }
    return null;
  }

  /// Validates a required text field.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  // ─── Firebase Error Parser ─────────────────────────────────────

  /// Converts Firebase error codes to human-readable messages.
  static String parseFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return AppConstants.errorUserNotFound;
      case 'wrong-password':
      case 'invalid-credential':
        return AppConstants.errorWrongPassword;
      case 'email-already-in-use':
        return AppConstants.errorEmailInUse;
      case 'weak-password':
        return AppConstants.errorWeakPassword;
      case 'invalid-email':
        return AppConstants.validEmailInvalid;
      case 'network-request-failed':
        return AppConstants.errorNetwork;
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'user-disabled':
        return 'Your account has been disabled. Contact support.';
      default:
        return AppConstants.errorGeneric;
    }
  }

  // ─── Snackbar Helper ───────────────────────────────────────────

  /// Shows a styled snackbar with an optional icon color.
  static void showSnackbar(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isSuccess = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final color = isError
        ? const Color(0xFFFF6B6B)
        : isSuccess
            ? const Color(0xFF00D4AA)
            : const Color(0xFF6C63FF);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : isSuccess
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFF0F0FF),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        duration: duration,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  // ─── Date Helpers ──────────────────────────────────────────────

  /// Returns true if the given date is before today (overdue).
  static bool isOverdue(DateTime date) {
    final today = DateTime.now();
    return date.isBefore(DateTime(today.year, today.month, today.day));
  }

  /// Returns true if the date is today.
  static bool isToday(DateTime date) {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }
}
