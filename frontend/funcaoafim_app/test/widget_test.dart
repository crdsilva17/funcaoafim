import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/app.dart';
import 'package:funcaoafim_app/core/api_client.dart';
import 'package:funcaoafim_app/core/token_storage.dart';
import 'package:funcaoafim_app/state/session_state.dart';
import 'package:funcaoafim_app/widgets/eixolab_logo.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resposta com corpo em UTF-8, como a API real devolve.
http.Response respostaJson(int status, Object corpo) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Future<void> abrirApp(WidgetTester tester, http.Client cliente) async {
  final api = ApiClient(baseUrl: 'http://teste', httpClient: cliente);
  final sessao = SessionState(api: api, storage: TokenStorage());
  await sessao.restaurarSessao();
  await tester.pumpWidget(FuncaoAfimApp(api: api, session: sessao));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('sem token salvo, abre a tela de login', (tester) async {
    await abrirApp(tester, MockClient((_) async => respostaJson(200, {})));

    expect(find.byType(LogoEixoLab), findsOneWidget);
    expect(find.text('Aprenda. Pratique. Evolua.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Criar conta'), findsOneWidget);
  });

  testWidgets('login recusado mostra a mensagem enviada pelo servidor', (tester) async {
    final cliente = MockClient((_) async => respostaJson(401, {'erro': 'E-mail ou senha inválidos.'}));
    await abrirApp(tester, cliente);

    await tester.enterText(find.byType(TextFormField).at(0), 'aluno@exemplo.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou senha inválidos.'), findsOneWidget);
  });

  testWidgets('campos inválidos mostram erro de validação sem chamar a API', (tester) async {
    var chamadas = 0;
    await abrirApp(tester, MockClient((_) async {
      chamadas++;
      return respostaJson(200, {});
    }));

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Informe o e-mail.'), findsOneWidget);
    expect(find.text('Informe a senha.'), findsOneWidget);
    expect(chamadas, 0);
  });
}
