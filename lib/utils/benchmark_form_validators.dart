/// Shared, pure validation and parsing rules for the salary benchmarking form.
///
/// Kept free of widget state (like `AuthValidators`) so `BenchmarkScreen` and
/// unit tests enforce identical rules offline with no backend calls.
abstract final class BenchmarkFormValidators {
  /// Upper exclusive bound on entered annual salary in local currency units.
  static const double maxSalaryAmount = 1000000000;

  static const String salaryRequiredMessage = 'Enter your current salary';
  static const String salaryInvalidMessage = 'Enter a valid numeric salary';
  static const String salaryNotPositiveMessage =
      'Salary must be greater than 0';
  static const String salaryTooLargeMessage =
      'Salary must be below 1,000,000,000';

  /// Required job role selection.
  static String? jobRole(String? value) =>
      selection(value, 'Select a job role');

  /// Required city/location selection.
  static String? city(String? value) => selection(value, 'Select a city');

  /// Required company size selection.
  static String? companySize(String? value) =>
      selection(value, 'Select a company size');

  /// Required experience range selection (years of experience lower bound).
  static String? experience(int? value) =>
      (value == null || value < 0) ? 'Select your experience range' : null;

  /// Generic required non-empty selection helper.
  static String? selection(Object? value, String message) {
    if (value == null) return message;
    if (value is String && value.trim().isEmpty) return message;
    return null;
  }

  /// Parses a salary string, tolerating thousands separators (e.g. `16,50,000`).
  ///
  /// Returns `null` for empty, non-numeric, NaN or infinite inputs.
  static double? parseSalary(String? value) {
    final String cleaned = (value ?? '').trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final double? parsed = double.tryParse(cleaned);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  /// Current annual salary: required, numeric, greater than 0 and below
  /// [maxSalaryAmount] in the selected market's currency.
  static String? currentSalary(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return salaryRequiredMessage;
    }
    final double? parsed = parseSalary(value);
    if (parsed == null) {
      return salaryInvalidMessage;
    }
    if (parsed <= 0) {
      return salaryNotPositiveMessage;
    }
    if (parsed >= maxSalaryAmount) {
      return salaryTooLargeMessage;
    }
    return null;
  }

  static bool isValidSalary(String? value) => currentSalary(value) == null;
}
