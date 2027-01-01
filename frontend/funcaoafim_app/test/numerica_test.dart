import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/theme/eixolab_tema.dart';
import 'package:funcaoafim_app/widgets/resposta_numerica.dart';

void main() {
  Future<List<String?>> abrir(WidgetTester tester) async {
    final valores = <String?>[];
    await tester.pumpWidget(MaterialApp(
      theme: EixoLabTema.claro(),
      home: Scaffold(
        body: RespostaNumerica(aoMudar: valores.add, aoEnviar: () {}),
      ),
    ));
    return valores;
  }

  testWidgets('botão de sinal coloca e tira o menos', (tester) async {
    final valores = await abrir(tester);
    await tester.enterText(find.byType(TextField), '4');
    await tester.tap(find.byKey(const Key('botao-sinal')));
    await tester.pump();
    expect(find.text('-4'), findsOneWidget);
    expect(valores.last, '-4');

    await tester.tap(find.byKey(const Key('botao-sinal')));
    await tester.pump();
    expect(valores.last, '4');
  });

  testWidgets('botão de sinal funciona com o campo vazio', (tester) async {
    final valores = await abrir(tester);
    await tester.tap(find.byKey(const Key('botao-sinal')));
    await tester.pump();
    expect(valores.last, '-');
    await tester.enterText(find.byType(TextField), '-2,5');
    expect(valores.last, '-2,5');
  });

  testWidgets('botão de fração só insere uma barra depois de um número', (tester) async {
    final valores = await abrir(tester);
    await tester.tap(find.byKey(const Key('botao-barra')));
    await tester.pump();
    expect(find.text('/'), findsNothing);

    await tester.enterText(find.byType(TextField), '1');
    await tester.tap(find.byKey(const Key('botao-barra')));
    await tester.pump();
    expect(valores.last, '1/');

    await tester.tap(find.byKey(const Key('botao-barra')));
    await tester.pump();
    expect(valores.last, '1/');
  });
}
