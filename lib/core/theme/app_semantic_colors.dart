import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/theme/app_colors.dart';

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color warning;
  final Color error;
  final Color textSecondary;
  final Color surfaceSubtle;
  final Color borderSubtle;

  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.error,
    required this.textSecondary,
    required this.surfaceSubtle,
    required this.borderSubtle,
  });

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    error: AppColors.lightError,
    textSecondary: AppColors.lightInkMuted,
    surfaceSubtle: AppColors.lightSurfaceLow,
    borderSubtle: AppColors.lightDivider,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    error: AppColors.darkError,
    textSecondary: AppColors.darkInkMuted,
    surfaceSubtle: AppColors.darkSurfaceLow,
    borderSubtle: AppColors.darkDivider,
  );

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? error, Color? textSecondary, Color? surfaceSubtle, Color? borderSubtle}) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      textSecondary: textSecondary ?? this.textSecondary,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
    );
  }

  @override
  AppSemanticColors lerp(covariant ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
    );
  }
}
