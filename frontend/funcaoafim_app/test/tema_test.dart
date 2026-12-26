import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/theme/eixolab_cores.dart';
import 'package:funcaoafim_app/theme/eixolab_tema.dart';
import 'package:funcaoafim_app/widgets/eixolab_logo.dart';

/// Razão de contraste WCAG entre duas cores.
double contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final claro = la > lb ? la : lb;
  final escuro = la > lb ? lb : la;
  return (claro + 0.05) / (escuro + 0.05);
}

void main() {
  test('o tema usa a paleta oficial da EixoLab', () {
    final tema = EixoLabTema.claro();
    expect(tema.colorScheme.primary, EixoLabCores.turquesa);
    expect(tema.colorScheme.secondary, EixoLabCores.azul);
    expect(tema.colorScheme.tertiary, EixoLabCores.ambar);
    expect(tema.scaffoldBackgroundColor, EixoLabCores.fundo);
    expect(tema.appBarTheme.backgroundColor, EixoLabCores.azul);
    expect(tema.textTheme.bodyMedium?.color, EixoLabCores.texto);
    expect(tema.textTheme.bodyMedium?.fontFamily, 'Roboto');
  });

  test('paleta oficial com os códigos pedidos', () {
    expect(EixoLabCores.azul.toARGB32(), 0xFF173B67);
    expect(EixoLabCores.turquesa.toARGB32(), 0xFF087E8B);
    expect(EixoLabCores.ambar.toARGB32(), 0xFFF2B544);
    expect(EixoLabCores.fundo.toARGB32(), 0xFFF3F6FA);
    expect(EixoLabCores.texto.toARGB32(), 0xFF263445);
    expect(EixoLabCores.sucesso.toARGB32(), 0xFF249B68);
    expect(EixoLabCores.erro.toARGB32(), 0xFFD9534F);
  });

  test('combinações principais têm contraste mínimo de 4,5:1', () {
    expect(contraste(EixoLabCores.branco, EixoLabCores.turquesa), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.branco, EixoLabCores.azul), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.texto, EixoLabCores.fundo), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.texto, EixoLabCores.ambar), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.textoSecundario, EixoLabCores.fundo), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.texto, EixoLabCores.sucessoClaro), greaterThanOrEqualTo(4.5));
    expect(contraste(EixoLabCores.texto, EixoLabCores.erroClaro), greaterThanOrEqualTo(4.5));
  });

  testWidgets('logotipo completo e símbolo renderizam nas duas versões', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: EixoLabTema.claro(),
      home: const Scaffold(
        body: Column(
          children: [
            LogoEixoLab(mostrarSlogan: true),
            LogoEixoLab(fundoEscuro: true, vertical: true),
            SimboloEixoLab(tamanho: 32),
          ],
        ),
      ),
    ));

    expect(find.byType(LogoEixoLab), findsNWidgets(2));
    expect(find.byType(SimboloEixoLab), findsNWidgets(3));
    expect(find.text('Aprenda. Pratique. Evolua.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
