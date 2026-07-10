import 'package:flutter/material.dart';
import 'package:motion_toast/motion_toast.dart';
import 'global_colors.dart';

/// Color constants
const Color successColor = Color(0xff28A745);
const Color successSideBarColor = Color(0xff144620);
const Color warningColor = Color(0xffFFC107);
const Color warningSideBarColor = Color(0xff006fad);
const Color errorColor = Color(0xffDC3545);
const Color errorSideBarColor = Color(0xff2E4058);
const Color infoColor = Color(0xFF00b4d8);
const Color infoSideBarColor = Color(0xFFfed9b7);

class AppToast {
  // Flag to prevent multiple toasts at the same time
  static bool _isToastVisible = false;

  /// Internal method to show Toast
  static void _showToast(
      BuildContext context,
      IconData icon,
      Color secondaryColor,
      String title,
      String description) {
    if (_isToastVisible) return;

    _isToastVisible = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      MotionToast(
        icon: icon,
        primaryColor: AppColors.scaffoldColor,
        secondaryColor: secondaryColor,
        title: Text(
          title,
          style: TextStyle(
            color: secondaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        description: Text(
          description,
          style: TextStyle(
            color: secondaryColor,
            fontWeight: FontWeight.w400,
            fontSize: 16,
          ),
        ),
        toastAlignment: const Alignment(0.5, -0.8),
        width: 320,
        height:90,
      ).show(context);

      // Reset flag after toast duration (default 3 sec)
      Future.delayed(const Duration(seconds: 3), () {
        _isToastVisible = false;
      });
    });
  }

  /// Error Toast
  static void showError(BuildContext context, String title, String description) {
    _showToast(context, Icons.error_outline, errorColor, title, description);
  }

  /// Success Toast
  static void showSuccess(BuildContext context, String title, String description) {
    _showToast(context, Icons.check_circle_outline, successColor, title, description);
  }

  /// Info Toast
  static void showInfo(BuildContext context, String title, String description) {
    _showToast(context, Icons.info_outline, infoColor, title, description);
  }
}
