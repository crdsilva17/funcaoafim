import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/app.dart';
import 'package:funcaoafim_app/core/api_client.dart';
import 'package:funcaoafim_app/core/token_storage.dart';
import 'package:funcaoafim_app/state/session_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _resposta(Object corpo, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Servidor com um módulo (id 1) e a questão 102 (equação), que o aluno sempre erra.
/// [revisaoFalha] faz o conteúdo de revisão responder com erro, para testar "Tentar de novo".
http.Client _servidor({bool Function()? revisaoFalha}) => MockClient((req) async {
      switch ('${req.method} ${req.url.path}') {
        case 'GET /api/me':
          return _resposta({
            'nome': 'Ana',
            'email': 'ana@exemplo.com',
            'pontos': 0,
            'nivel': 1,
            'pontosParaProximoNivel': 100,
            'questoesAcertadas': 0,
            'totalQuestoes': 1,
          });
        case 'GET /api/modulos':
          return _resposta([
            {
              'id': 1,
              'ordem': 1,
              'titulo': 'Conhecimentos prévios',
              'descricao': 'Plano cartesiano e equação do 1º grau.',
              'totalQuestoes': 1,
              'questoesAcertadas': 0,
              'percentual': 0,
              'desbloqueado': true,
            },
          ]);
        case 'GET /api/modulos/1/questoes':
          return _resposta([
            {
              'id': 102,
              'ordem': 1,
              'tipo': 'NUMERICA',
              'enunciado': 'Resolva a equação 2x + 6 = 14. Qual é o valor de x?',
              'opcoes': <String>[],
              'pontos': 10,
              'acertada': false,
              'secaoRevisao': 'equacao',
            },
          ]);
        case 'GET /api/revisao':
          return _resposta({
            'visaoGeral': {
              'id': 0,
              'titulo': 'Visão geral da função afim',
              'resumo': 'O essencial em uma tela.',
            },
            'modulos': [
              {'id': 1, 'titulo': 'Conhecimentos prévios', 'resumo': 'Plano e equação.'},
            ],
          });
        case 'GET /api/revisao/0':
          return _resposta({
            'moduloId': 0,
            'titulo': 'Visão geral da função afim',
            'resumo': 'O essencial em uma tela.',
            'secoes': [
              {
                'codigo': 'o-que-e',
                'titulo': 'O que é uma função afim',
                'blocos': [
                  {'tipo': 'FORMULA', 'titulo': null, 'texto': 'f(x) = ax + b', 'a': null, 'b': null},
                ],
              },
            ],
          });
        case 'GET /api/revisao/1':
          if (revisaoFalha != null && revisaoFalha()) {
            return _resposta({'erro': 'Falha ao carregar a revisão.'}, 500);
          }
          return _resposta({
            'moduloId': 1,
            'titulo': 'Conhecimentos prévios',
            'resumo': 'Plano e equação.',
            'secoes': [
              {
                'codigo': 'plano',
                'titulo': 'O plano cartesiano',
                'blocos': [
                  {'tipo': 'TEXTO', 'titulo': null, 'texto': 'Dois eixos perpendiculares.', 'a': null, 'b': null},
                ],
              },
              {
                'codigo': 'equacao',
                'titulo': 'Equação do 1º grau',
                'blocos': [
                  {'tipo': 'TEXTO', 'titulo': null, 'texto': 'Isole o x.', 'a': null, 'b': null},
                  {
                    'tipo': 'EXEMPLO',
                    'titulo': 'Resolva 6x − 5 = 13',
                    'texto': '6x = 18\nx = 3',
                    'a': null,
                    'b': null,
                  },
                  {'tipo': 'GRAFICO', 'titulo': null, 'texto': null, 'a': 1.0, 'b': -2.0},
                ],
              },
            ],
          });
        case 'POST /api/questoes/102/responder':
          return _resposta({
            'correta': false,
            'feedback': 'Falta dividir os dois lados por 2.',
            'explicacao': null,
            'pontosGanhos': 0,
            'pontosTotais': 0,
            'nivel': 1,
            'subiuDeNivel': false,
            'percentualModulo': 0,
            'moduloConcluido': false,
            'novasConquistas': <Object>[],
          });
      }
      return _resposta({'erro': 'Rota inesperada'}, 404);
    });

Future<void> _abrirLogado(WidgetTester tester, {bool Function()? revisaoFalha}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'auth_token': 'token-de-teste'});
  final api = ApiClient(baseUrl: 'http://teste', httpClient: _servidor(revisaoFalha: revisaoFalha));
  final sessao = SessionState(api: api, storage: TokenStorage());
  await sessao.restaurarSessao();
  await tester.pumpWidget(FuncaoAfimApp(api: api, session: sessao));
  await tester.pumpAndSettle();
}

Future<void> _errarQuestao(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Conhecimentos prévios'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Conhecimentos prévios'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), '8');
  await tester.pump();
  await tester.tap(find.text('Responder'));
  await tester.pumpAndSettle();
  expect(find.text('Ainda não'), findsOneWidget);
}

void main() {
  testWidgets('da trilha, o aluno abre a revisão e lê a visão geral do servidor', (tester) async {
    await _abrirLogado(tester);

    await tester.tap(find.text('Relembre o conteúdo'));
    await tester.pumpAndSettle();
    expect(find.text('Relembre a função afim'), findsOneWidget);
    expect(find.text('Conhecimentos prévios'), findsOneWidget);

    await tester.tap(find.text('Visão geral da função afim'));
    await tester.pumpAndSettle();
    expect(find.text('O que é uma função afim'), findsOneWidget);
    expect(find.text('f(x) = ax + b'), findsWidgets);
  });

  testWidgets('ao errar, "Revisar o conteúdo" abre a seção indicada pela questão e volta', (tester) async {
    await _abrirLogado(tester);
    await _errarQuestao(tester);

    await tester.ensureVisible(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();

    expect(find.text('Revisão: Conhecimentos prévios'), findsOneWidget);
    expect(find.text('Equação do 1º grau'), findsOneWidget);
    expect(find.text('Relacionado à questão'), findsOneWidget);
    expect(find.text('Resolva 6x − 5 = 13'), findsOneWidget); // exemplo com valores diferentes da questão

    await tester.tap(find.text('Voltar para a questão'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não'), findsOneWidget); // a questão continua como estava
  });

  testWidgets('falha ao carregar a revisão mostra o erro e permite tentar de novo', (tester) async {
    var falhar = true;
    await _abrirLogado(tester, revisaoFalha: () => falhar);
    await _errarQuestao(tester);

    await tester.ensureVisible(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();
    expect(find.text('Falha ao carregar a revisão.'), findsOneWidget);

    falhar = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Equação do 1º grau'), findsOneWidget);
  });
}
