/// Form validators (error prevention: catch problems before they reach Firebase).
class Validators {
  Validators._();

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email address';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Use at least 6 characters';
    return null;
  }

  static String? phone(String? v) {
    final digits = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.isEmpty) return 'Phone number is required';
    return RegExp(r'^\+?\d{9,13}$').hasMatch(digits)
        ? null
        : 'Enter a valid phone number';
  }

  static String? studentId(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Student ID is required';
    return RegExp(r'^\d{10}$').hasMatch(value)
        ? null
        : 'Student ID is 10 digits (e.g. 2024643144)';
  }

  static String? positiveInt(String? v, [String field = 'Value']) {
    final n = int.tryParse((v ?? '').trim());
    return (n == null || n <= 0) ? '$field must be a positive number' : null;
  }
}
