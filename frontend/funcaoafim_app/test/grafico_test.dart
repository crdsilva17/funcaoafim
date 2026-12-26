import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/core/desafios_reta.dart';
import 'package:funcaoafim_app/core/grafico_utils.dart';
import 'package:funcaoafim_app/widgets/grafico_reta.dart';
import 'package:funcaoafim_app/widgets/resposta_reta.dart';

void main() {
  group('desafiosDeReta', () {
    test('o gabarito de cada questão passa por todos os pontos', () {
      // Gabaritos cadastrados no back-end (V2__conteudo_inicial.sql): "a;b".
      const gabaritos = {
        404: [2.0, 1.0],
        504: [-2.0, 4.0],
        804: [5.0, 10.0],
      };
      expect(desafiosDeReta.keys.toSet(), gabaritos.keys.toSet());
      gabaritos.forEach((id, ab) {
        for (final p in desafiosDeReta[id]!.pontos) {
          expect(
            retaPassaPeloPonto(ab[0], ab[1], p),
            isTrue,
            reason: 'questão $id, ponto (${p.x}, ${p.y})',
          );
        }
      });
    });

    test('a posição inicial dos sliders (a=1, b=0) nunca já é a resposta', () {
      for (final desafio in desafiosDeReta.values) {
        final todos = desafio.pontos.every(
          (p) => retaPassaPeloPonto(RespostaReta.inicialA, RespostaReta.inicialB, p),
        );
        expect(todos, isFalse);
      }
    });
  });

  group('calcularViewport', () {
    test('inclui a origem, todos os pontos e tem pelo menos 6 unidades por eixo', () {
      for (final desafio in desafiosDeReta.values) {
        final v = calcularViewport(desafio.pontos);
        expect(v.xMin <= 0 && v.xMax >= 0, isTrue);
        expect(v.yMin <= 0 && v.yMax >= 0, isTrue);
        expect(v.largura, greaterThanOrEqualTo(6));
        expect(v.altura, greaterThanOrEqualTo(6));
        for (final p in desafio.pontos) {
          expect(p.x >= v.xMin && p.x <= v.xMax, isTrue);
          expect(p.y >= v.yMin && p.y <= v.yMax, isTrue);
        }
      }
    });

    test('sem pontos mostra de -10 a 10', () {
      final v = calcularViewport(const []);
      expect([v.xMin, v.xMax, v.yMin, v.yMax], [-10, 10, -10, 10]);
    });
  });

  test('passoDaGrade escolhe 1, 2 ou 5 vezes uma potência de 10', () {
    expect(passoDaGrade(6), closeTo(1, 1e-9));
    expect(passoDaGrade(20), closeTo(2, 1e-9));
    expect(passoDaGrade(42), closeTo(5, 1e-9));
    expect(passoDaGrade(100), closeTo(10, 1e-9));
  });

  test('formatarNumero usa vírgula e sinal de menos tipográfico', () {
    expect(formatarNumero(2), '2');
    expect(formatarNumero(-3), '−3');
    expect(formatarNumero(2.5), '2,5');
    expect(formatarNumero(-0.5), '−0,5');
    expect(formatarNumero(0), '0');
  });

  testWidgets('RespostaReta mostra gráfico, lei e orientação, e avisa ao mexer no slider',
      (tester) async {
    String? ultima;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: RespostaReta(
            desafio: desafiosDeReta[404],
            aoMudar: (valor) => ultima = valor,
          ),
        ),
      ),
    ));

    expect(find.byType(GraficoReta), findsOneWidget);
    expect(find.text('f(x) = x'), findsOneWidget);
    expect(find.textContaining('Arraste os controles'), findsOneWidget);
    expect(ultima, isNull);

    await tester.drag(find.byType(Slider).first, const Offset(60, 0));
    await tester.pump();

    expect(ultima, isNotNull);
    expect(ultima, contains(';'));
  });

  testWidgets('RespostaReta sem desafio cadastrado mostra só a reta', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: RespostaReta(aoMudar: (_) {})),
      ),
    ));

    expect(find.byType(GraficoReta), findsOneWidget);
    expect(find.textContaining('Arraste os controles'), findsNothing);
  });
}
