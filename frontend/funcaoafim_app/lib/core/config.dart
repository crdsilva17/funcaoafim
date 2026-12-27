import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuração do app.
///
/// A URL do back-end pode ser trocada sem mexer no código:
///   flutter run -d chrome                                           -> http://localhost:8080
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080     -> emulador Android
///   flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080 -> celular na mesma rede
///   flutter build web --dart-define=API_BASE_URL=same-origin        -> web servida pelo próprio Spring
///   flutter build apk --dart-define=API_BASE_URL=https://SEU-APP.up.railway.app
class AppConfig {
  AppConfig._();

  static const String _configurada = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  /// "same-origin" usa o endereço de onde a página foi aberta (só na web).
  static String get apiBaseUrl =>
      _configurada == 'same-origin' && kIsWeb ? Uri.base.origin : _configurada;
}
