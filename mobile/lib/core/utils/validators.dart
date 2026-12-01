class Validators {
  static String? requiredField(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? name(String? v) {
    final e = requiredField(v, 'Name');
    if (e != null) return e;
    return v!.trim().length < 2 ? 'Name is too short' : null;
  }

  static String? email(String? v) {
    final e = requiredField(v, 'Email');
    if (e != null) return e;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim());
    return ok ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    final e = requiredField(v, 'Password');
    if (e != null) return e;
    return v!.length < 6 ? 'At least 6 characters' : null;
  }
}