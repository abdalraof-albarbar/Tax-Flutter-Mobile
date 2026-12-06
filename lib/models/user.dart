class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.isActive,
    required this.mustChangePassword,
  });

  final int id;
  final String name;
  final String email;
  final bool isActive;
  final bool mustChangePassword;

  factory User.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! int ||
        json['name'] is! String ||
        json['email'] is! String ||
        json['role'] is! String ||
        json['is_active'] is! bool ||
        json['must_change_password'] is! bool) {
      throw const FormatException(
        'بيانات المستخدم المستلمة من الخادم غير مكتملة أو غير صالحة.',
      );
    }
    if (json['role'] != 'inspector') {
      throw const FormatException(
        'هذا الحساب غير مسموح له باستخدام تطبيق المفتشين.',
      );
    }
    if (json['is_active'] != true) {
      throw const FormatException('الحساب غير نشط.');
    }
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      isActive: json['is_active'] as bool,
      mustChangePassword: json['must_change_password'] as bool,
    );
  }
}
