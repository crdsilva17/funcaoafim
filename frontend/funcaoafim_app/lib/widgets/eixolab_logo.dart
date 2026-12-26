import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/eixolab_cores.dart';
import '../theme/eixolab_marca.dart';

/// Símbolo da EixoLab: livro aberto (conhecimento), linha ascendente com nós (evolução)
/// e formas geométricas (matemática e tecnologia). Desenhado em código, sem imagens.
///
/// [fundoEscuro] troca as cores para uso sobre azul-escuro.
class SimboloEixoLab extends StatelessWidget {
  const SimboloEixoLab({super.key, this.tamanho = 48, this.fundoEscuro = false});

  final double tamanho;
  final bool fundoEscuro;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: tamanho,
        child: CustomPaint(painter: _SimboloPainter(fundoEscuro: fundoEscuro)),
      ),
    );
  }
}

/// Logotipo completo: símbolo + "EixoLab" (+ slogan opcional).
class LogoEixoLab extends StatelessWidget {
  const LogoEixoLab({
    super.key,
    this.tamanhoSimbolo = 48,
    this.fundoEscuro = false,
    this.mostrarSlogan = false,
    this.vertical = false,
  });

  final double tamanhoSimbolo;
  final bool fundoEscuro;
  final bool mostrarSlogan;

  /// Símbolo acima do nome (telas de entrada); senão, lado a lado (barras).
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final corEixo = fundoEscuro ? EixoLabCores.branco : EixoLabCores.azul;
    final corLab = fundoEscuro ? EixoLabCores.ambar : EixoLabCores.turquesa;
    final tamanhoNome = tamanhoSimbolo * (vertical ? 0.62 : 0.6);

    final nome = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Eixo', style: TextStyle(color: corEixo)),
          TextSpan(text: 'Lab', style: TextStyle(color: corLab)),
        ],
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: tamanhoNome,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.1,
        ),
      ),
      textAlign: vertical ? TextAlign.center : TextAlign.start,
    );

    final slogan = Text(
      EixoLabMarca.slogan,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: math.max(12, tamanhoSimbolo * 0.26),
        color: fundoEscuro ? EixoLabCores.azulClaro : EixoLabCores.textoSecundario,
        letterSpacing: 0.3,
      ),
    );

    final simbolo = SimboloEixoLab(tamanho: tamanhoSimbolo, fundoEscuro: fundoEscuro);

    return Semantics(
      label: mostrarSlogan ? '${EixoLabMarca.nome}. ${EixoLabMarca.slogan}' : EixoLabMarca.nome,
      child: ExcludeSemantics(
        child: vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  simbolo,
                  SizedBox(height: tamanhoSimbolo * 0.15),
                  nome,
                  if (mostrarSlogan) ...[const SizedBox(height: 4), slogan],
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  simbolo,
                  SizedBox(width: tamanhoSimbolo * 0.22),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [nome, if (mostrarSlogan) slogan],
                  ),
                ],
              ),
      ),
    );
  }
}

/// Mesma geometria de `design/marca/gerar_marca.py` (área de 100 × 100).
class _SimboloPainter extends CustomPainter {
  _SimboloPainter({required this.fundoEscuro});

  final bool fundoEscuro;

  @override
  void paint(Canvas canvas, Size size) {
    final e = size.shortestSide / 100;
    Offset p(double x, double y) => Offset(x * e, y * e);

    final corPaginaEsq = fundoEscuro ? EixoLabCores.branco : EixoLabCores.azul;
    const corPaginaDir = EixoLabCores.turquesa;

    Path pagina({required bool direita}) {
      double x(double v) => direita ? 100 - v : v;
      return Path()
        ..moveTo(x(47) * e, 84 * e)
        ..cubicTo(x(37) * e, 77 * e, x(22) * e, 74 * e, x(9) * e, 76 * e)
        ..lineTo(x(9) * e, 40 * e)
        ..cubicTo(x(22) * e, 38 * e, x(37) * e, 42 * e, x(47) * e, 51 * e)
        ..close();
    }

    canvas.drawPath(pagina(direita: false), Paint()..color = corPaginaEsq);
    canvas.drawPath(pagina(direita: true), Paint()..color = corPaginaDir);

    // Linha ascendente com nós.
    final nos = [p(20, 32), p(40, 23), p(56, 28), p(78, 10)];
    final linha = Paint()
      ..color = EixoLabCores.ambar
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.6 * e
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final caminho = Path()..moveTo(nos[0].dx, nos[0].dy);
    for (final n in nos.skip(1)) {
      caminho.lineTo(n.dx, n.dy);
    }
    canvas.drawPath(caminho, linha);

    final no = Paint()..color = EixoLabCores.ambar;
    for (final n in nos.take(3)) {
      canvas.drawCircle(n, 3.8 * e, no);
    }

    // Ponta de seta no último nó.
    final dir = (nos[3] - nos[2]);
    final u = dir / dir.distance;
    final perp = Offset(-u.dy, u.dx);
    final fim = nos[3];
    final seta = Path()
      ..moveTo((fim + u * 7 * e).dx, (fim + u * 7 * e).dy)
      ..lineTo((fim - u * 2 * e + perp * 6 * e).dx, (fim - u * 2 * e + perp * 6 * e).dy)
      ..lineTo((fim - u * 2 * e - perp * 6 * e).dx, (fim - u * 2 * e - perp * 6 * e).dy)
      ..close();
    canvas.drawPath(seta, no);
  }

  @override
  bool shouldRepaint(_SimboloPainter antigo) => antigo.fundoEscuro != fundoEscuro;
}
