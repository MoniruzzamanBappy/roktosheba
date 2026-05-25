// ─────────────────────────────────────────────
//  Form Validators
// ─────────────────────────────────────────────

class Validators {
  Validators._();

  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final regex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // optional
    if (text.length < 8) return 'Enter a valid phone number';
    return null;
  }

  static String? phoneRequired(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Phone number is required';
    if (text.length < 10) return 'Enter a valid phone number';
    return null;
  }

  static String? positiveInt(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid number';
    }
    return null;
  }

  static String? url(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // optional
    final regex = RegExp(r'^https?://');
    if (!regex.hasMatch(text)) {
      return 'Enter a valid URL (starts with http:// or https://)';
    }
    return null;
  }
}
