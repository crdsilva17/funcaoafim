import 'dart:math' as math;

import 'desafios_reta.dart';

/// Região do plano que o gráfico mostra.
class Viewport {
  const Viewport(this.xMin, this.xMax, this.yMin, this.yMax);

  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  double get largura => xMax - xMin;
  double get altura => yMax - yMin;
}

/// Tamanho mínimo, em unidades, de cada eixo (evita um gráfico "esticado" demais).
const double _extensaoMinima = 6;

/// Calcula a região visível a partir dos pontos do desafio: inclui a origem e todos os pontos,
/// com uma folga. Não depende dos sliders, então os eixos não mudam enquanto o aluno ajusta a e b.
Viewport calcularViewport(List<PontoReta> pontos) {
  if (pontos.isEmpty) return const Viewport(-10, 10, -10, 10);

  var xMin = 0.0, xMax = 0.0, yMin = 0.0, yMax = 0.0;
  for (final p in pontos) {
    xMin = math.min(xMin, p.x);
    xMax = math.max(xMax, p.x);
    yMin = math.min(yMin, p.y);
    yMax = math.max(yMax, p.y);
  }
  final (x0, x1) = _expandir(xMin, xMax);
  final (y0, y1) = _expandir(yMin, yMax);
  return Viewport(x0, x1, y0, y1);
}

(double, double) _expandir(double minimo, double maximo) {
  final folga = math.max((maximo - minimo) * 0.2, 1.0);
  var inicio = minimo - folga;
  var fim = maximo + folga;
  if (fim - inicio < _extensaoMinima) {
    final centro = (inicio + fim) / 2;
    inicio = centro - _extensaoMinima / 2;
    fim = centro + _extensaoMinima / 2;
  }
  return (inicio, fim);
}

/// Espaçamento "bonito" da grade (1, 2, 5 vezes uma potência de 10) para cerca de 10 divisões.
double passoDaGrade(double intervalo) {
  const alvo = 10;
  final minimo = intervalo / alvo;
  final potencia = math.pow(10, (math.log(minimo) / math.ln10).floor()).toDouble();
  for (final multiplo in const [1, 2, 5, 10]) {
    if (multiplo * potencia >= minimo) return multiplo * potencia;
  }
  return 10 * potencia;
}

/// 2 -> "2", -3 -> "−3", 2.5 -> "2,5" (vírgula decimal e sinal de menos tipográfico).
String formatarNumero(double valor) {
  final texto = valor == valor.roundToDouble()
      ? valor.toInt().toString()
      : valor.toStringAsFixed(1).replaceAll('.', ',');
  return texto.replaceFirst('-', '−');
}
