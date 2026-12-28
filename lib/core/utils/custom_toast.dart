import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/config/app_constants.dart';
import 'package:notes_app/core/theme/app_colors.dart';
import 'package:toastification/toastification.dart';

abstract final class CustomToast {
  static void showSuccess(String title, String message) {
    _show(
      title: title,
      message: message,
      type: ToastificationType.success,
      accentColor: AppColors.lightSuccess,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  static void showError(String title, String message) {
    _show(title: title, message: message, type: ToastificationType.error, accentColor: AppColors.lightError, icon: Icons.error_outline_rounded);
  }

  static void showInfo(String title, String message) {
    _show(title: title, message: message, type: ToastificationType.info, accentColor: AppColors.primary, icon: Icons.info_outline_rounded);
  }

  static void _show({
    required String title,
    required String message,
    required ToastificationType type,
    required Color accentColor,
    required IconData icon,
  }) {
    toastification.show(
      type: type,
      style: ToastificationStyle.flat,
      autoCloseDuration: const Duration(seconds: 3),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      description: Text(message, style: const TextStyle(fontSize: 13)),
      alignment: Alignment.topCenter,
      borderRadius: BorderRadius.circular(AppConstants.radiusInput),
      primaryColor: accentColor,
      icon: Icon(icon, size: 20),
      showProgressBar: false,
      closeOnClick: true,
      pauseOnHover: true,
      dragToClose: true,
    );
  }
}
