/// Configuração do app.
///
/// A URL do back-end pode ser trocada sem mexer no código:
///   flutter run -d chrome                                          -> http://localhost:8080
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080    -> emulador Android
///   flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8080 -> celular na mesma rede
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}
