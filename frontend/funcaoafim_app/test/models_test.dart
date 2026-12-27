import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/models/modulo_resumo.dart';
import 'package:funcaoafim_app/models/questao.dart';
import 'package:funcaoafim_app/models/resposta_resultado.dart';
import 'package:funcaoafim_app/models/revisao.dart';

void main() {
  test('Questao.fromJson lê tipo, alternativas e pontos', () {
    final q = Questao.fromJson({
      'id': 101,
      'ordem': 1,
      'tipo': 'MULTIPLA_ESCOLHA',
      'enunciado': 'Em qual quadrante está o ponto (−3, 2)?',
      'opcoes': ['1º quadrante', '2º quadrante'],
      'pontos': 10,
      'acertada': false,
    });
    expect(q.tipo, TipoQuestao.multiplaEscolha);
    expect(q.opcoes, ['1º quadrante', '2º quadrante']);
    expect(q.pontos, 10);
  });

  test('Questao.fromJson aceita questão sem alternativas', () {
    final q = Questao.fromJson({
      'id': 404,
      'ordem': 4,
      'tipo': 'RETA',
      'enunciado': 'Ajuste a e b.',
      'opcoes': <String>[],
      'pontos': 15,
      'acertada': true,
    });
    expect(q.tipo, TipoQuestao.reta);
    expect(q.opcoes, isEmpty);
    expect(q.acertada, isTrue);
  });

  test('TipoQuestao.deApi rejeita tipo desconhecido', () {
    expect(() => TipoQuestao.deApi('OUTRO'), throwsFormatException);
  });

  test('RespostaResultado.fromJson aceita explicação nula e conquistas', () {
    final r = RespostaResultado.fromJson({
      'correta': false,
      'feedback': 'Você trocou a e b.',
      'explicacao': null,
      'pontosGanhos': 0,
      'pontosTotais': 25,
      'nivel': 1,
      'subiuDeNivel': false,
      'percentualModulo': 25,
      'moduloConcluido': false,
      'novasConquistas': [
        {'id': 1, 'titulo': 'Primeiros passos', 'descricao': 'x', 'conquistada': true},
      ],
    });
    expect(r.correta, isFalse);
    expect(r.explicacao, isNull);
    expect(r.novasConquistas.single.titulo, 'Primeiros passos');
  });

  test('ModuloResumo.fromJson', () {
    final m = ModuloResumo.fromJson({
      'id': 2,
      'ordem': 2,
      'titulo': 'Conceito de função',
      'descricao': 'd',
      'totalQuestoes': 4,
      'questoesAcertadas': 3,
      'percentual': 75,
      'desbloqueado': true,
    });
    expect(m.percentual, 75);
    expect(m.desbloqueado, isTrue);
  });

  test('Questao.fromJson lê a seção de revisão (pode vir nula)', () {
    final base = {
      'id': 102,
      'ordem': 2,
      'tipo': 'NUMERICA',
      'enunciado': 'Resolva.',
      'opcoes': <String>[],
      'pontos': 10,
      'acertada': false,
    };
    expect(Questao.fromJson({...base, 'secaoRevisao': 'equacao'}).secaoRevisao, 'equacao');
    expect(Questao.fromJson({...base, 'secaoRevisao': null}).secaoRevisao, isNull);
    expect(Questao.fromJson(base).secaoRevisao, isNull);
  });

  test('ConteudoRevisao.fromJson lê seções e todos os tipos de bloco', () {
    final c = ConteudoRevisao.fromJson({
      'moduloId': 5,
      'titulo': 'Gráficos',
      'resumo': 'Retas.',
      'secoes': [
        {
          'codigo': 'reta',
          'titulo': 'A reta',
          'blocos': [
            {'tipo': 'TEXTO', 'titulo': null, 'texto': 'Texto', 'a': null, 'b': null},
            {'tipo': 'FORMULA', 'titulo': null, 'texto': 'f(x) = ax + b', 'a': null, 'b': null},
            {'tipo': 'EXEMPLO', 'titulo': 'Enunciado', 'texto': 'Passos', 'a': null, 'b': null},
            {'tipo': 'DICA', 'titulo': null, 'texto': 'Dica', 'a': null, 'b': null},
            {'tipo': 'GRAFICO', 'titulo': null, 'texto': null, 'a': 2, 'b': -3.5},
          ],
        },
      ],
    });
    expect(c.moduloId, 5);
    final blocos = c.secoes.single.blocos;
    expect(c.secoes.single.id, 'reta');
    expect(blocos.map((b) => b.tipo), TipoBloco.values);
    expect(blocos[2].titulo, 'Enunciado');
    expect(blocos.last.a, 2.0);
    expect(blocos.last.b, -3.5);
  });

  test('IndiceRevisao.fromJson e tipo de bloco desconhecido', () {
    final i = IndiceRevisao.fromJson({
      'visaoGeral': {'id': 0, 'titulo': 'Visão geral', 'resumo': 'R'},
      'modulos': [
        {'id': 1, 'titulo': 'M1', 'resumo': 'R1'},
      ],
    });
    expect(i.visaoGeral.id, 0);
    expect(i.modulos.single.titulo, 'M1');
    expect(() => TipoBloco.deApi('OUTRO'), throwsFormatException);
  });
}
