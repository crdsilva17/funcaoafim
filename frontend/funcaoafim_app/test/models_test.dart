import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/models/modulo_resumo.dart';
import 'package:funcaoafim_app/models/questao.dart';
import 'package:funcaoafim_app/models/resposta_resultado.dart';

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
}
