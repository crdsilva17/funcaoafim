import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/app.dart';
import 'package:funcaoafim_app/core/api_client.dart';
import 'package:funcaoafim_app/core/conteudo_revisao.dart';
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
http.Client _servidor() => MockClient((req) async {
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
            },
          ]);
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

Future<void> _abrirLogado(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'auth_token': 'token-de-teste'});
  final api = ApiClient(baseUrl: 'http://teste', httpClient: _servidor());
  final sessao = SessionState(api: api, storage: TokenStorage());
  await sessao.restaurarSessao();
  await tester.pumpWidget(FuncaoAfimApp(api: api, session: sessao));
  await tester.pumpAndSettle();
}

void main() {
  group('conteúdo de revisão', () {
    test('há conteúdo para os 8 módulos, com seções e blocos', () {
      for (var m = 1; m <= 8; m++) {
        final c = conteudoDoModulo(m);
        expect(c, isNotNull, reason: 'módulo $m sem conteúdo');
        expect(c!.secoes, isNotEmpty);
        for (final s in c.secoes) {
          expect(s.blocos, isNotEmpty, reason: 'seção ${s.id} vazia');
        }
      }
      expect(conteudoDoModulo(99), isNull);
      expect(visaoGeral.secoes, isNotEmpty);
    });

    test('toda questão do conteúdo inicial aponta para uma seção do seu módulo', () {
      for (var m = 1; m <= 8; m++) {
        final ids = conteudoDoModulo(m)!.secoes.map((s) => s.id).toSet();
        for (var q = 1; q <= 4; q++) {
          final secao = secaoDaQuestao[m * 100 + q];
          expect(secao, isNotNull, reason: 'questão ${m * 100 + q} sem seção');
          expect(ids, contains(secao), reason: 'questão ${m * 100 + q} → $secao');
        }
      }
    });

    test('ids de seção são únicos dentro de cada módulo', () {
      for (final c in [...conteudosDosModulos, visaoGeral]) {
        final ids = c.secoes.map((s) => s.id).toList();
        expect(ids.toSet().length, ids.length, reason: 'módulo ${c.moduloId}');
      }
    });
  });

  testWidgets('da trilha, o aluno abre a revisão e lê a visão geral', (tester) async {
    await _abrirLogado(tester);

    await tester.tap(find.text('Relembre o conteúdo'));
    await tester.pumpAndSettle();
    expect(find.text('Relembre a função afim'), findsOneWidget);
    expect(find.text('Conhecimentos prévios'), findsOneWidget);

    await tester.tap(find.text(visaoGeral.titulo));
    await tester.pumpAndSettle();
    expect(find.text('O que é uma função afim'), findsOneWidget);
    expect(find.text('f(x) = ax + b'), findsWidgets);
  });

  testWidgets('ao errar, "Revisar o conteúdo" abre a seção certa e volta à questão', (tester) async {
    await _abrirLogado(tester);

    await tester.ensureVisible(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conhecimentos prévios'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '8');
    await tester.pump();
    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não'), findsOneWidget);

    await tester.ensureVisible(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revisar o conteúdo'));
    await tester.pumpAndSettle();

    expect(find.text('Revisão: Conhecimentos prévios'), findsOneWidget);
    expect(find.text('Equação do 1º grau'), findsOneWidget);
    expect(find.text('Relacionado à questão'), findsOneWidget);

    await tester.ensureVisible(find.text('Voltar para a questão'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voltar para a questão'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não'), findsOneWidget); // a questão continua como estava
  });
}
