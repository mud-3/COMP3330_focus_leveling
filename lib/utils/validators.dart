/// Validators
///
/// Provides input validation utilities for forms and user input.
///
/// **Available Validators**:
/// - [validateRequired]: Ensures a field is not empty
/// - [validateDateOrder]: Ensures end date is after start date
class Validators {
  /// Validates that a required field is not empty.
  ///
  /// Returns an error message if [value] is null or empty, otherwise null.
  /// The [fieldName] is used in the error message.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates that an end date is after a start date.
  ///
  /// Returns an error message if [end] is before [start], otherwise null.
  static String? validateDateOrder(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      return 'End time must be after start time';
    }
    return null;
  }
}
