class ApiConfig {
  ApiConfig(String rawBaseUrl) : baseUrl = _validate(rawBaseUrl);

  final Uri baseUrl;
  Uri get apiRoot => baseUrl.resolve('/api/flutter/');

  static Uri _validate(String raw) {
    final value = raw.trim();
    final uri = Uri.tryParse(value);
    if (value.isEmpty ||
        uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !const {'http', 'https'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty ||
        uri.path != '' && uri.path != '/') {
      throw const FormatException(
        'إعداد عنوان الخادم غير صالح. شغّل التطبيق مع --dart-define=API_BASE_URL=https://عنوان-الخادم',
      );
    }
    return uri;
  }
}
