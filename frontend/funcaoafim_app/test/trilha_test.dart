import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/app.dart';
import 'package:funcaoafim_app/core/api_client.dart';
import 'package:funcaoafim_app/core/token_storage.dart';
import 'package:funcaoafim_app/state/session_state.dart';
import 'package:funcaoafim_app/widgets/resposta_reta.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _resposta(Object corpo, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Servidor de mentira com 2 módulos (o 2º bloqueado) e 1 questão de múltipla escolha no módulo 1.
http.Client _servidor() {
  // Depois de responder a questão 101, o servidor passa a devolver o progresso novo.
  var respondida = false;
  return MockClient((req) async {
      switch ('${req.method} ${req.url.path}') {
        case 'GET /api/me':
          return _resposta({
            'nome': 'Ana',
            'email': 'ana@exemplo.com',
            'pontos': respondida ? 15 : 0,
            'nivel': 1,
            'pontosParaProximoNivel': respondida ? 85 : 100,
            'questoesAcertadas': respondida ? 1 : 0,
            'totalQuestoes': 2,
          });
        case 'GET /api/me/conquistas':
          return _resposta([
            {
              'id': 1,
              'titulo': 'Primeiros passos',
              'descricao': 'Acertou sua primeira questão.',
              'conquistada': respondida,
            },
            {
              'id': 2,
              'titulo': 'Quinteto',
              'descricao': 'Acertou 5 seguidas.',
              'conquistada': false,
            },
          ]);
        case 'GET /api/modulos':
          return _resposta([
            {
              'id': 1,
              'ordem': 1,
              'titulo': 'Conhecimentos prévios',
              'descricao': 'Plano cartesiano e equação do 1º grau.',
              'totalQuestoes': 1,
              'questoesAcertadas': respondida ? 1 : 0,
              'percentual': respondida ? 100 : 0,
              'desbloqueado': true,
            },
            {
              'id': 2,
              'ordem': 2,
              'titulo': 'Conceito de função',
              'descricao': 'Relação entre grandezas.',
              'totalQuestoes': 1,
              'questoesAcertadas': 0,
              'percentual': 0,
              'desbloqueado': respondida,
            },
          ]);
        case 'GET /api/modulos/1/questoes':
          return _resposta([
            {
              'id': 101,
              'ordem': 1,
              'tipo': 'MULTIPLA_ESCOLHA',
              'enunciado': 'Em qual quadrante está o ponto (−3, 2)?',
              'opcoes': ['1º quadrante', '2º quadrante', '3º quadrante', '4º quadrante'],
              'pontos': 10,
              'acertada': false,
            },
          ]);
        case 'POST /api/questoes/101/responder':
          respondida = true;
          return _resposta({
            'correta': true,
            'feedback': 'Correto!',
            'explicacao': 'Com x < 0 e y > 0, o ponto fica no 2º quadrante.',
            'pontosGanhos': 15,
            'pontosTotais': 15,
            'nivel': 1,
            'subiuDeNivel': false,
            'percentualModulo': 100,
            'moduloConcluido': true,
            'novasConquistas': [
              {
                'id': 1,
                'titulo': 'Primeiros passos',
                'descricao': 'Acertou sua primeira questão.',
                'conquistada': true,
              },
            ],
          });
      }
      return _resposta({'erro': 'Rota inesperada'}, 404);
    });
}

/// Abre o app já com um token salvo, como se o aluno tivesse entrado antes.
Future<void> _abrirLogado(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'auth_token': 'token-de-teste'});
  final api = ApiClient(baseUrl: 'http://teste', httpClient: _servidor());
  final sessao = SessionState(api: api, storage: TokenStorage());
  await sessao.restaurarSessao();
  await tester.pumpWidget(FuncaoAfimApp(api: api, session: sessao));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('trilha lista os módulos e mostra o bloqueio do segundo', (tester) async {
    await _abrirLogado(tester);

    expect(find.text('Olá, Ana!'), findsOneWidget);
    // Placar sempre visível na barra superior.
    expect(find.text('Nível 1 • 0 pts'), findsOneWidget);
    expect(find.text('Faltam 100 pontos para o nível 2'), findsOneWidget);
    expect(find.text('Conhecimentos prévios'), findsOneWidget);
    expect(find.text('Conceito de função'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.ensureVisible(find.text('Conceito de função'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conceito de função'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Acerte pelo menos 70%'), findsOneWidget);
  });

  testWidgets('responder uma questão certa mostra feedback, pontos e resumo', (tester) async {
    await _abrirLogado(tester);

    await tester.ensureVisible(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();
    expect(find.text('Questão 1 de 1'), findsOneWidget);

    // O botão só habilita depois de escolher uma alternativa.
    await tester.tap(find.text('2º quadrante'));
    await tester.pump();
    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();

    expect(find.text('Correto!'), findsOneWidget);
    expect(find.text('+15 pts'), findsOneWidget);
    expect(find.text('Módulo concluído!'), findsOneWidget);
    expect(find.text('Conquista: Primeiros passos'), findsOneWidget);

    // Comemoração do módulo concluído (diálogo): só aparece para fatos novos.
    expect(find.text('Parabéns!'), findsOneWidget);
    expect(find.text('Conquista desbloqueada: Primeiros passos'), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver resultado'));
    await tester.pumpAndSettle();

    expect(find.text('Você acertou 100% do módulo.'), findsOneWidget);
    expect(find.text('O próximo módulo está liberado.'), findsOneWidget);
  });

  testWidgets('ao voltar da trilha, módulo concluído e próximo liberado sem recarregar',
      (tester) async {
    await _abrirLogado(tester);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);

    await tester.ensureVisible(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2º quadrante'));
    await tester.pump();
    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();

    // O placar da própria tela do módulo já mostra os pontos.
    expect(find.text('Nível 1 • 15 pts'), findsOneWidget);

    await tester.tap(find.text('Continuar')); // fecha o diálogo de comemoração
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver resultado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voltar à trilha'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(find.text('Nível 1 • 15 pts'), findsOneWidget);
    expect(find.text('Faltam 85 pontos para o nível 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget); // módulo 1 concluído
    expect(find.byIcon(Icons.lock_outline), findsNothing); // módulo 2 liberado
  });

  testWidgets('tocar no placar abre o perfil com as conquistas', (tester) async {
    await _abrirLogado(tester);

    await tester.tap(find.text('Nível 1 • 0 pts'));
    await tester.pumpAndSettle();

    expect(find.text('Meu perfil'), findsOneWidget);
    expect(find.text('Questões acertadas: 0 de 2'), findsOneWidget);
    expect(find.text('Conquistas (0 de 2)'), findsOneWidget);
    expect(find.text('Primeiros passos'), findsOneWidget);
  });

  testWidgets('concluir a trilha inteira avisa que não há mais pontos a ganhar', (tester) async {
    var respondida = false;
    final cliente = MockClient((req) async {
      switch ('${req.method} ${req.url.path}') {
        case 'GET /api/me':
          return _resposta({
            'nome': 'Ana',
            'email': 'ana@exemplo.com',
            'pontos': respondida ? 15 : 0,
            'nivel': 1,
            'pontosParaProximoNivel': respondida ? 85 : 100,
            'questoesAcertadas': respondida ? 1 : 0,
            'totalQuestoes': 1,
          });
        case 'GET /api/modulos':
          return _resposta([
            {
              'id': 1,
              'ordem': 1,
              'titulo': 'Único módulo',
              'descricao': 'Só um.',
              'totalQuestoes': 1,
              'questoesAcertadas': respondida ? 1 : 0,
              'percentual': respondida ? 100 : 0,
              'desbloqueado': true,
            },
          ]);
        case 'GET /api/modulos/1/questoes':
          return _resposta([
            {
              'id': 101,
              'ordem': 1,
              'tipo': 'MULTIPLA_ESCOLHA',
              'enunciado': 'Em qual quadrante está o ponto (−3, 2)?',
              'opcoes': ['1º quadrante', '2º quadrante'],
              'pontos': 10,
              'acertada': respondida,
            },
          ]);
        case 'POST /api/questoes/101/responder':
          respondida = true;
          return _resposta({
            'correta': true,
            'feedback': 'Correto!',
            'explicacao': 'Segundo quadrante.',
            'pontosGanhos': 15,
            'pontosTotais': 15,
            'nivel': 1,
            'subiuDeNivel': false,
            'percentualModulo': 100,
            'moduloConcluido': true,
            'novasConquistas': [],
          });
      }
      return _resposta({'erro': 'Rota inesperada'}, 404);
    });
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'auth_token': 'token-de-teste'});
    final api = ApiClient(baseUrl: 'http://teste', httpClient: cliente);
    final sessao = SessionState(api: api, storage: TokenStorage());
    await sessao.restaurarSessao();
    await tester.pumpWidget(FuncaoAfimApp(api: api, session: sessao));
    await tester.pumpAndSettle();

    expect(find.text('Escolha uma parada do mapa para continuar.'), findsOneWidget);

    await tester.ensureVisible(find.text('Único módulo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Único módulo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2º quadrante'));
    await tester.pump();
    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();

    expect(find.text('Trilha concluída!'), findsOneWidget); // diálogo
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver resultado'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sua pontuação é final'), findsOneWidget);
    await tester.tap(find.text('Voltar à trilha'));
    await tester.pumpAndSettle();

    expect(find.text('Trilha concluída!'), findsOneWidget); // aviso na trilha
    expect(find.text('Escolha uma parada do mapa para continuar.'), findsNothing);
    expect(find.textContaining('Faltam'), findsNothing);
    expect(find.text('Pontuação final: você acertou todas as questões.'), findsOneWidget);
    expect(find.text('Concluído • revisar não soma pontos'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsWidgets);
  });

  group('RespostaReta', () {
    test('formata a resposta enviada à API com ponto decimal', () {
      expect(RespostaReta.respostaInicial, '1;0');
      expect(RespostaReta.formatarResposta(2, 1), '2;1');
      expect(RespostaReta.formatarResposta(-2, 4), '-2;4');
      expect(RespostaReta.formatarResposta(0.5, -1.5), '0.5;-1.5');
    });

    test('formata a lei da função para exibição', () {
      expect(RespostaReta.formatarLei(2, 1), 'f(x) = 2x + 1');
      expect(RespostaReta.formatarLei(2, 0), 'f(x) = 2x');
      expect(RespostaReta.formatarLei(1, -2.5), 'f(x) = x − 2.5');
      expect(RespostaReta.formatarLei(-1, 3), 'f(x) = −x + 3');
      expect(RespostaReta.formatarLei(0, 4), 'f(x) = 4');
      expect(RespostaReta.formatarLei(-2, -1), 'f(x) = −2x − 1');
    });
  });
}
