import 'package:material_ui/material_ui.dart';

import '../core/desafios_reta.dart';
import 'grafico_reta.dart';

/// Desafio da reta: o aluno ajusta a e b com sliders, vê a reta no gráfico e a resposta é enviada como "a;b".
class RespostaReta extends StatefulWidget {
  const RespostaReta({super.key, required this.aoMudar, this.desafio});

  static const double inicialA = 1;
  static const double inicialB = 0;

  /// Resposta correspondente aos valores iniciais dos sliders ("1;0").
  static String get respostaInicial => formatarResposta(inicialA, inicialB);

  final ValueChanged<String?> aoMudar;

  /// Pontos e rótulos do gráfico. Null mostra só a reta.
  final DesafioReta? desafio;

  /// 2 -> "2", 0.5 -> "0.5", -1 -> "-1" (ponto decimal, como a API espera).
  static String formatarCoeficiente(double valor) {
    return valor == valor.roundToDouble()
        ? valor.toInt().toString()
        : valor.toStringAsFixed(1);
  }

  /// Formato enviado à API: "a;b".
  static String formatarResposta(double a, double b) =>
      '${formatarCoeficiente(a)};${formatarCoeficiente(b)}';

  /// Lei para exibição: f(x) = 2x + 1, f(x) = −x + 3, f(x) = 4.
  static String formatarLei(double a, double b) {
    String n(double v) => formatarCoeficiente(v).replaceFirst('-', '−');
    final termoA = a == 0 ? '' : (a == 1 ? 'x' : (a == -1 ? '−x' : '${n(a)}x'));
    if (termoA.isEmpty) return 'f(x) = ${n(b)}';
    if (b == 0) return 'f(x) = $termoA';
    final sinal = b > 0 ? '+' : '−';
    return 'f(x) = $termoA $sinal ${n(b.abs())}';
  }

  @override
  State<RespostaReta> createState() => _RespostaRetaState();
}

class _RespostaRetaState extends State<RespostaReta> {
  double _a = RespostaReta.inicialA;
  double _b = RespostaReta.inicialB;

  void _mudou() {
    setState(() {});
    widget.aoMudar(RespostaReta.formatarResposta(_a, _b));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final lei = RespostaReta.formatarLei(_a, _b);
    final pontos = widget.desafio?.pontos ?? const <PontoReta>[];
    final todosNaReta =
        pontos.isNotEmpty && pontos.every((p) => retaPassaPeloPonto(_a, _b, p));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Gráfico da reta $lei',
          child: GraficoReta(a: _a, b: _b, desafio: widget.desafio),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tema.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            lei,
            style: tema.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: tema.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _LinhaSlider(
          rotulo: 'a',
          valor: _a,
          aoMudar: (v) {
            _a = v;
            _mudou();
          },
        ),
        _LinhaSlider(
          rotulo: 'b',
          valor: _b,
          aoMudar: (v) {
            _b = v;
            _mudou();
          },
        ),
        if (pontos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: todosNaReta
                ? Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('A reta passa por todos os pontos. Confirme a resposta.'),
                      ),
                    ],
                  )
                : Text(
                    'Arraste os controles até a reta passar por todos os pontos.',
                    style: tema.textTheme.bodySmall,
                  ),
          ),
      ],
    );
  }
}

class _LinhaSlider extends StatelessWidget {
  const _LinhaSlider({required this.rotulo, required this.valor, required this.aoMudar});

  final String rotulo;
  final double valor;
  final ValueChanged<double> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Text(rotulo, style: Theme.of(context).textTheme.titleMedium),
        ),
        Expanded(
          child: Slider(
            min: -10,
            max: 10,
            divisions: 40, // passos de 0,5
            value: valor,
            label: RespostaReta.formatarCoeficiente(valor),
            onChanged: aoMudar,
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            RespostaReta.formatarCoeficiente(valor).replaceFirst('-', '−'),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
