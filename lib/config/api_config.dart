/// Single place to change the API host.
///
/// After you move the backend, edit [baseUrl] only.
/// Keep the path, drop a trailing slash.
///
/// Production:
///   https://darkbrown.astack.co/backend/public
/// Local XAMPP:
///   http://localhost/darkbrown/backend/public
/// Android emulator talking to this PC:
///   http://10.0.2.2/darkbrown/backend/public
class ApiConfig {
  ApiConfig._();

  /// Change this URL when the server changes.
  /// You can also override it at run time:
  /// flutter run --dart-define=API_BASE_URL=http://localhost/darkbrown/backend/public
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://darkbrown.astack.co/backend/public',
  );

  /// App version sent with QR scans. Keep this above 0 so the backend
  /// treats the client as a current app.
  static const String scanVersion = '2';

  static Uri uri(String path, [Map<String, String>? query]) {
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$baseUrl/$clean').replace(queryParameters: query);
  }
}
