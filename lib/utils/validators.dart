class Validators {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateDateOrder(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      return 'End time must be after start time';
    }
    return null;
  }
}
