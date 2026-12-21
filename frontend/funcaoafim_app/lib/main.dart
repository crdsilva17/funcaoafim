import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/config.dart';
import 'core/token_storage.dart';
import 'state/session_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiClient(baseUrl: AppConfig.apiBaseUrl);
  final sessao = SessionState(api: api, storage: TokenStorage());
  unawaited(sessao.restaurarSessao());

  runApp(FuncaoAfimApp(api: api, session: sessao));
}
