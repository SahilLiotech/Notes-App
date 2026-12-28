import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _monthDayFormat = DateFormat('MMM d');
  static final DateFormat _fullDateFormat = DateFormat('MMM d, y');

  static String formatRelative(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) {
      return 'Today, ${_timeFormat.format(date)}';
    }
    if (diffDays == 1) {
      return 'Yesterday';
    }
    if (date.year == reference.year) {
      return _monthDayFormat.format(date);
    }
    return _fullDateFormat.format(date);
  }

  static String formatFull(DateTime date) {
    return '${_fullDateFormat.format(date)} · ${_timeFormat.format(date)}';
  }
}
