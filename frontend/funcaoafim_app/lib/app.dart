import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/conteudo_api.dart';
import 'screens/auth_gate.dart';
import 'state/progresso_state.dart';
import 'state/session_state.dart';

/// Raiz do app. Recebe as dependências prontas para facilitar os testes.
class FuncaoAfimApp extends StatelessWidget {
  const FuncaoAfimApp({super.key, required this.api, required this.session});

  final ApiClient api;
  final SessionState session;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        Provider<ConteudoApi>(create: (_) => ConteudoApi(api)),
        ChangeNotifierProvider<SessionState>.value(value: session),
        ChangeNotifierProvider<ProgressoState>(
          create: (context) =>
              ProgressoState(api: context.read<ConteudoApi>(), session: session),
        ),
      ],
      child: MaterialApp(
        title: 'Função Afim',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF3F51B5),
        ),
        home: const AuthGate(),
      ),
    );
  }
}
