import 'package:material_ui/material_ui.dart';
import 'package:notes_app/core/theme/app_colors.dart';
import 'package:notes_app/core/theme/app_semantic_colors.dart';
import 'package:notes_app/core/theme/app_text_theme.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE4E4E7),
      onPrimaryContainer: AppColors.lightInk,
      secondary: AppColors.lightInkMuted,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.lightSurfaceLow,
      onSecondaryContainer: AppColors.lightInk,
      tertiary: AppColors.primary,
      onTertiary: Colors.white,
      error: AppColors.lightError,
      onError: Colors.white,
      surface: AppColors.lightCanvas,
      onSurface: AppColors.lightInk,
      surfaceContainerLowest: AppColors.lightSurface,
      surfaceContainerLow: AppColors.lightSurfaceLow,
      surfaceContainer: AppColors.lightSurfaceLow,
      surfaceContainerHigh: AppColors.lightSurfaceHigh,
      onSurfaceVariant: AppColors.lightInkMuted,
      outline: AppColors.lightBorder,
      outlineVariant: AppColors.lightDivider,
    );

    return _buildTheme(colorScheme: colorScheme, semantic: AppSemanticColors.light, baseTextTheme: ThemeData.light().textTheme);
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: Color(0xFF09090B),
      primaryContainer: Color(0xFF27272A),
      onPrimaryContainer: AppColors.darkInk,
      secondary: AppColors.darkInkMuted,
      onSecondary: AppColors.darkCanvas,
      secondaryContainer: AppColors.darkSurfaceLow,
      onSecondaryContainer: AppColors.darkInk,
      tertiary: AppColors.darkPrimary,
      onTertiary: Color(0xFF09090B),
      error: AppColors.darkError,
      onError: Color(0xFF2B0B08),
      surface: AppColors.darkCanvas,
      onSurface: AppColors.darkInk,
      surfaceContainerLowest: AppColors.darkSurface,
      surfaceContainerLow: AppColors.darkSurfaceLow,
      surfaceContainer: AppColors.darkSurfaceLow,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      onSurfaceVariant: AppColors.darkInkMuted,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkDivider,
    );

    return _buildTheme(colorScheme: colorScheme, semantic: AppSemanticColors.dark, baseTextTheme: ThemeData.dark().textTheme);
  }

  static ThemeData _buildTheme({required ColorScheme colorScheme, required AppSemanticColors semantic, required TextTheme baseTextTheme}) {
    final textTheme = AppTextTheme.build(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colorScheme.onSurface),
      disabledColor: colorScheme.onSurface.withValues(alpha: 0.48),
      extensions: [semantic],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: colorScheme.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: colorScheme.error)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(44, 44))),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        selectedColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        labelStyle: textTheme.labelMedium?.copyWith(color: colorScheme.onSurface, fontWeight: FontWeight.w500),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: colorScheme.onPrimary, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: colorScheme.outline)),
        textStyle: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: colorScheme.outline)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        elevation: 0,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
    );
  }
}
