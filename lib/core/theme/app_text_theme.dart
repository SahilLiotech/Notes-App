import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern geometric typography scale using Plus Jakarta Sans.
abstract final class AppTextTheme {
  static TextTheme build(TextTheme base) {
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(base);
    return jakarta.copyWith(
      headlineMedium: jakarta.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.7, height: 1.15),
      headlineSmall: jakarta.headlineSmall?.copyWith(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.2),
      titleLarge: jakarta.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.2, height: 1.3),
      titleMedium: jakarta.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.2, height: 1.35),
      titleSmall: jakarta.titleSmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35),
      bodyLarge: jakarta.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w400, height: 1.55),
      bodyMedium: jakarta.bodyMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45),
      bodySmall: jakarta.bodySmall?.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4),
      labelLarge: jakarta.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600, height: 1.2),
      labelMedium: jakarta.labelMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w500, height: 1.2),
      labelSmall: jakarta.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w500, height: 1.2),
    );
  }
}
