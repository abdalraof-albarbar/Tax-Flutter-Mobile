class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.retryAfterSeconds});
  final String message;
  final int? statusCode;
  final int? retryAfterSeconds;

  bool get isUnauthorized => statusCode == 401;

  /// The server answers in English; the inspector reads Arabic.
  /// Messages without a status code are already Arabic (network errors).
  ApiException inArabic() {
    final arabic = switch ((statusCode, message)) {
      (null, _) => message,
      (401, _) => 'انتهت الجلسة. سجّل الدخول مرة أخرى.',
      (403, 'This account has no employee record') =>
        'حسابك غير مربوط بسجل موظف. تواصل مع الإدارة.',
      (403, _) => 'لا تملك صلاحية لتنفيذ هذا الإجراء.',
      (404, 'This visit has no report yet') => 'لا يوجد محضر لهذه الزيارة بعد.',
      (404, _) => 'العنصر غير موجود أو غير مسند إليك.',
      (409, 'This visit already has a report') =>
        'هذه الزيارة لديها محضر بالفعل.',
      (409, 'This visit cannot be started before its date') =>
        'لا يمكن بدء الزيارة قبل يومها.',
      (409, _) => 'حالة الزيارة تغيّرت. حدّث الصفحة ثم أعد المحاولة.',
      (413, _) => 'حجم الملف أكبر من المسموح.',
      (422, final text) when text.startsWith('You must be within') =>
        'أنت بعيد عن المحل حسب الخادم. اقترب منه ثم أعد المحاولة.',
      (422, _) =>
        'البيانات المرسلة غير مقبولة من الخادم. راجعها ثم أعد المحاولة.',
      (429, _) => 'محاولات كثيرة. انتظر قليلًا ثم أعد المحاولة.',
      (final int code, _) when code >= 500 =>
        'حدث خطأ في الخادم. حاول مرة أخرى لاحقًا.',
      _ => 'تعذر إكمال الطلب (رمز $statusCode).',
    };
    return ApiException(arabic, statusCode: statusCode);
  }

  @override
  String toString() => message;
}
