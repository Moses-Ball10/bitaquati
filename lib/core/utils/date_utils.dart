import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class AppDateUtils {
  AppDateUtils._();

  static bool _initialized = false;

  static Future<void> init() async {
    if (!_initialized) {
      await initializeDateFormatting('ar', null);
      _initialized = true;
    }
  }

  /// Format date in Arabic (e.g. "٢١ يونيو ٢٠٢٦")
  static String formatDate(DateTime date) {
    return DateFormat.yMMMMd('ar').format(date);
  }

  /// Format date short (e.g. "٢١/٦/٢٠٢٦")
  static String formatDateShort(DateTime date) {
    return DateFormat.yMd('ar').format(date);
  }

  /// Format time in Arabic (e.g. "٨:٠٠ م")
  static String formatTime(DateTime date) {
    return DateFormat.jm('ar').format(date);
  }

  /// Format relative time (e.g. "اليوم", "أمس", "منذ ٣ أيام")
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateOnly).inDays;

    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'أمس';
    if (diff < 7) return 'منذ $diff أيام';
    if (diff < 30) return 'منذ ${diff ~/ 7} أسابيع';
    return formatDateShort(date);
  }

  /// Format next review (e.g. "غداً", "بعد ٣ أيام")
  static String formatNextReview(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = dateOnly.difference(today).inDays;

    if (diff <= 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    if (diff < 7) return 'بعد $diff أيام';
    if (diff < 30) return 'بعد ${diff ~/ 7} أسابيع';
    return formatDateShort(date);
  }

  /// Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if a new cycle should start
  static bool shouldResetCycle(DateTime cycleStart, int intervalDays) {
    final now = DateTime.now();
    final nextCycle = cycleStart.add(Duration(days: intervalDays));
    return now.isAfter(nextCycle) || now.isAtSameMomentAs(nextCycle);
  }

  /// Get the start of today
  static DateTime get todayStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Get date key for stats snapshots (YYYY-MM-DD)
  static String dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
