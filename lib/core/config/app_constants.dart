abstract final class AppConstants {
  static const String appName = 'PeekNote';
  static const String notesBoxName = 'notes';
  static const String settingsBoxName = 'app_settings';

  static const double radiusPill = 8.0;
  static const double radiusInput = 8.0;
  static const double radiusCard = 16.0;

  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 1024.0;

  static const String categoryAll = 'All';
  static const String categoryAiGenerated = 'AI Generated';
  static const List<String> defaultCategories = ['Personal', 'Work', 'Ideas', 'Study', 'Tasks', categoryAiGenerated];
}
