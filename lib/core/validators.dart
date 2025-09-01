class Validators {
  static String? requiredField(String? v, {String name = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$name is required';
    return null;
  }

  static String? email(String? v) {
    if (requiredField(v, name: 'Email') != null) return requiredField(v, name: 'Email');
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? v) {
    if (requiredField(v, name: 'Password') != null) return requiredField(v, name: 'Password');
    final value = v!;
    if (value.length < 8) return 'Min 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Include uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Include lowercase letter';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Include a number';
    return null;
  }
}