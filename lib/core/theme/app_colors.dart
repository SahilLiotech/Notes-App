import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Light Mode (Cool Zinc)
  static const Color lightCanvas = Color(0xFFF4F4F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFE4E4E7);
  static const Color lightSurfaceHigh = Color(0xFFD4D4D8);
  static const Color lightInk = Color(0xFF09090B);
  static const Color lightInkMuted = Color(0xFF52525B);
  static const Color lightBorder = Color(0xFF71717A);
  static const Color lightDivider = Color(0xFFE4E4E7);

  // Dark Mode (True Zinc Obsidian)
  static const Color darkCanvas = Color(0xFF09090B);
  static const Color darkSurface = Color(0xFF141417);
  static const Color darkSurfaceLow = Color(0xFF1D1D22);
  static const Color darkSurfaceHigh = Color(0xFF27272E);
  static const Color darkInk = Color(0xFFFAFAFA);
  static const Color darkInkMuted = Color(0xFFA1A1AA);
  static const Color darkBorder = Color(0xFF71717A);
  static const Color darkDivider = Color(0xFF27272A);

  // Crisp Monochrome Accents (matching Pinterest references)
  static const Color primary = Color(0xFF111113);
  static const Color darkPrimary = Color(0xFFFAFAFA);
  static const Color lightError = Color(0xFFDC2626);
  static const Color darkError = Color(0xFFF87171);
  static const Color lightSuccess = Color(0xFF16A34A);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color darkWarning = Color(0xFFFBBF24);

  /// Adaptive note tint keys stored in `NoteModel.colorKey`.
  static const String tintDefault = 'default';
  static const String tintBlue = 'blue';
  static const String tintMint = 'mint';
  static const String tintViolet = 'violet';
  static const String tintRose = 'rose';

  static const List<String> noteTintKeys = [tintDefault, tintBlue, tintMint, tintViolet, tintRose];

  static Color resolveNoteTint(String? key, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (key) {
      tintBlue => isDark ? const Color(0xFF121C2D) : const Color(0xFFEFF6FF),
      tintMint => isDark ? const Color(0xFF10211A) : const Color(0xFFECFDF5),
      tintViolet => isDark ? const Color(0xFF1B1629) : const Color(0xFFF5F3FF),
      tintRose => isDark ? const Color(0xFF261419) : const Color(0xFFFFF1F2),
      _ => isDark ? darkSurface : lightSurface,
    };
  }
}
