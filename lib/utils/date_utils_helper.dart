/// Date Utilities Helper
///
/// Provides common date formatting and comparison utilities.
///
/// **Available Methods**:
/// - [formatDate]: Format date as 'yyyy-MM-dd'
/// - [formatTime]: Format time as 'HH:mm'
/// - [formatDateTime]: Format combined date and time
/// - [isSameDay]: Check if two dates are on the same calendar day
import 'package:intl/intl.dart';

class DateUtilsHelper {
  /// Formats the [date] as a string in the format 'yyyy-MM-dd'.
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Formats the [date] as a string representing the time in the format 'HH:mm'.
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Formats the [date] as a string in the format 'yyyy-MM-dd HH:mm'.
  static String formatDateTime(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  /// Checks if two [DateTime] objects, [date1] and [date2], represent the same calendar day.
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
