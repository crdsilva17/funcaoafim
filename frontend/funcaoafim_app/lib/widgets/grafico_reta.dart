import 'package:material_ui/material_ui.dart' hide Viewport;

import '../core/desafios_reta.dart';
import '../core/grafico_utils.dart';
import '../theme/eixolab_cores.dart';

/// Plano cartesiano com a reta y = a·x + b e os pontos do desafio.
/// Pontos por onde a reta passa ficam verdes.
class GraficoReta extends StatelessWidget {
  const GraficoReta({
    super.key,
    required this.a,
    required this.b,
    required this.desafio,
  });

  final double a;
  final double b;

  /// Null para questões de reta sem dados cadastrados: mostra só a reta.
  final DesafioReta? desafio;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final pontos = desafio?.pontos ?? const <PontoReta>[];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 340),
        child: AspectRatio(
          aspectRatio: 1.6,
          child: CustomPaint(
            painter: _RetaPainter(
              a: a,
              b: b,
              pontos: pontos,
              viewport: calcularViewport(pontos),
              rotuloX: desafio?.rotuloX ?? 'x',
              rotuloY: desafio?.rotuloY ?? 'y',
              corFundo: cores.surface,
              corGrade: cores.outlineVariant,
              corEixo: cores.outline,
              corTexto: cores.onSurfaceVariant,
              corLinha: cores.primary, // turquesa
              corPonto: cores.secondary, // azul-escuro
              corAcerto: EixoLabCores.sucesso,
            ),
          ),
        ),
      ),
    );
  }
}

class _RetaPainter extends CustomPainter {
  _RetaPainter({
    required this.a,
    required this.b,
    required this.pontos,
    required this.viewport,
    required this.rotuloX,
    required this.rotuloY,
    required this.corFundo,
    required this.corGrade,
    required this.corEixo,
    required this.corTexto,
    required this.corLinha,
    required this.corPonto,
    required this.corAcerto,
  });

  final double a;
  final double b;
  final List<PontoReta> pontos;
  final Viewport viewport;
  final String rotuloX;
  final String rotuloY;
  final Color corFundo;
  final Color corGrade;
  final Color corEixo;
  final Color corTexto;
  final Color corLinha;
  final Color corPonto;
  final Color corAcerto;

  static const double _margemEsquerda = 40;
  static const double _margemDireita = 14;
  static const double _margemTopo = 14;
  static const double _margemBase = 28;

  TextStyle get _estilo => TextStyle(fontSize: 11, color: corTexto);

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(
      _margemEsquerda,
      _margemTopo,
      size.width - _margemDireita,
      size.height - _margemBase,
    );
    double px(double x) => area.left + (x - viewport.xMin) / viewport.largura * area.width;
    double py(double y) => area.bottom - (y - viewport.yMin) / viewport.altura * area.height;

    canvas.drawRect(area, Paint()..color = corFundo);

    // Grade e números nas bordas.
    final grade = Paint()
      ..color = corGrade
      ..strokeWidth = 1;
    final passoX = passoDaGrade(viewport.largura);
    for (var k = (viewport.xMin / passoX).ceil(); k * passoX <= viewport.xMax + 1e-9; k++) {
      final x = k * passoX;
      canvas.drawLine(Offset(px(x), area.top), Offset(px(x), area.bottom), grade);
      _texto(canvas, formatarNumero(x), Offset(px(x), area.bottom + 4), ancoraX: 0.5);
    }
    final passoY = passoDaGrade(viewport.altura);
    for (var k = (viewport.yMin / passoY).ceil(); k * passoY <= viewport.yMax + 1e-9; k++) {
      final y = k * passoY;
      canvas.drawLine(Offset(area.left, py(y)), Offset(area.right, py(y)), grade);
      _texto(canvas, formatarNumero(y), Offset(area.left - 6, py(y)), ancoraX: 1, ancoraY: 0.5);
    }

    // Eixos (x = 0 e y = 0) e moldura.
    final eixo = Paint()
      ..color = corEixo
      ..strokeWidth = 2;
    canvas.drawLine(Offset(px(0), area.top), Offset(px(0), area.bottom), eixo);
    canvas.drawLine(Offset(area.left, py(0)), Offset(area.right, py(0)), eixo);
    canvas.drawRect(
      area,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = corGrade
        ..strokeWidth = 1,
    );
    _texto(canvas, rotuloX, Offset(area.right - 4, py(0) - 4), ancoraX: 1, ancoraY: 1);
    _texto(canvas, rotuloY, Offset(px(0) + 6, area.top + 2));

    // Reta, recortada à área do gráfico.
    canvas.save();
    canvas.clipRect(area);
    canvas.drawLine(
      Offset(px(viewport.xMin), py(a * viewport.xMin + b)),
      Offset(px(viewport.xMax), py(a * viewport.xMax + b)),
      Paint()
        ..color = corLinha
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Pontos do desafio.
    for (final ponto in pontos) {
      final centro = Offset(px(ponto.x), py(ponto.y));
      final naReta = retaPassaPeloPonto(a, b, ponto);
      canvas.drawCircle(centro, 7, Paint()..color = naReta ? corAcerto : corFundo);
      canvas.drawCircle(
        centro,
        7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = naReta ? corAcerto : corPonto,
      );

      final rotulo = '(${formatarNumero(ponto.x)}, ${formatarNumero(ponto.y)})';
      final medida = _medir(rotulo);
      final cabeNaDireita = centro.dx + 10 + medida.width <= area.right;
      _texto(
        canvas,
        rotulo,
        Offset(cabeNaDireita ? centro.dx + 10 : centro.dx - 10, centro.dy - 8),
        ancoraX: cabeNaDireita ? 0 : 1,
        ancoraY: 1,
      );
      medida.dispose();
    }
  }

  TextPainter _medir(String texto) {
    return TextPainter(
      text: TextSpan(text: texto, style: _estilo),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  /// Desenha [texto] ancorado em [posicao]: ancora 0 = início, 0,5 = centro, 1 = fim.
  void _texto(Canvas canvas, String texto, Offset posicao,
      {double ancoraX = 0, double ancoraY = 0}) {
    final tp = _medir(texto);
    tp.paint(canvas, Offset(posicao.dx - tp.width * ancoraX, posicao.dy - tp.height * ancoraY));
    tp.dispose();
  }

  @override
  bool shouldRepaint(covariant _RetaPainter antigo) {
    return antigo.a != a ||
        antigo.b != b ||
        !identical(antigo.pontos, pontos) ||
        antigo.corLinha != corLinha ||
        antigo.corGrade != corGrade ||
        antigo.corTexto != corTexto;
  }
}
