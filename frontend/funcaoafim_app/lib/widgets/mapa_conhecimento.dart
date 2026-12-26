import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/modulo_resumo.dart';
import '../theme/eixolab_cores.dart';

/// Mapa do conhecimento: a trilha de módulos como um caminho sinuoso,
/// do "Início da jornada" até a "Chegada".
///
/// Cada módulo é uma parada: bloqueada (cadeado), atual (turquesa, com halo),
/// em andamento (anel de progresso) ou concluída (verde).
class MapaConhecimento extends StatefulWidget {
  const MapaConhecimento({
    super.key,
    required this.modulos,
    required this.trilhaConcluida,
    required this.aoTocar,
  });

  final List<ModuloResumo> modulos;
  final bool trilhaConcluida;
  final void Function(ModuloResumo modulo) aoTocar;

  @override
  State<MapaConhecimento> createState() => _MapaConhecimentoState();
}

class _MapaConhecimentoState extends State<MapaConhecimento> {
  static const double _alturaLinha = 156;
  static const double _topo = 44;
  static const double _raioNo = 34;

  final GlobalKey _chaveAtual = GlobalKey();

  /// Índice do módulo em que o aluno está: o primeiro liberado e ainda incompleto.
  int? get _indiceAtual {
    final i = widget.modulos.indexWhere((m) => m.desbloqueado && m.percentual < 100);
    return i == -1 ? null : i;
  }

  @override
  void initState() {
    super.initState();
    // Em listas longas, leva a tela até a parada atual (só rola se ela não for a primeira).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final atual = _indiceAtual;
      final contexto = _chaveAtual.currentContext;
      if (!mounted || contexto == null || atual == null || atual == 0) return;
      Scrollable.ensureVisible(
        contexto,
        alignment: 0.4,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final modulos = widget.modulos;
    final n = modulos.length;
    final atual = _indiceAtual;

    return LayoutBuilder(
      builder: (context, restricoes) {
        final largura = restricoes.maxWidth;
        final esquerda = math.max(_raioNo + 14, largura * 0.2);
        final direita = largura - esquerda;
        double xDe(int linha) => linha.isEven ? esquerda : direita;
        double yDe(int linha) => _topo + linha * _alturaLinha;

        // Linha 0 = início; linhas 1..n = módulos; linha n+1 = chegada.
        final pontos = <Offset>[
          Offset(esquerda, yDe(0)),
          for (var i = 0; i < n; i++) Offset(xDe(i), yDe(i + 1)),
          Offset(xDe(n), yDe(n + 1)),
        ];
        final trechosAtivos = <bool>[
          true,
          for (var i = 1; i < n; i++) modulos[i].desbloqueado,
          widget.trilhaConcluida,
        ];
        final altura = yDe(n + 1) + 70;

        return SizedBox(
          height: altura,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _CaminhoPainter(pontos: pontos, ativos: trechosAtivos),
                ),
              ),
              ..._parada(
                centro: pontos.first,
                largura: largura,
                noEsquerda: true,
                no: _NoEspecial(icone: Icons.flag, ativo: true),
                titulo: 'Início da jornada',
                detalhe: 'Siga o caminho até a chegada.',
              ),
              for (var i = 0; i < n; i++)
                ..._moduloNoMapa(modulos[i], pontos[i + 1], largura, i == atual),
              ..._parada(
                centro: pontos.last,
                largura: largura,
                noEsquerda: xDe(n) == esquerda,
                no: _NoEspecial(icone: Icons.emoji_events, ativo: widget.trilhaConcluida),
                titulo: widget.trilhaConcluida ? 'Você chegou!' : 'Chegada',
                detalhe: widget.trilhaConcluida
                    ? 'Todos os módulos concluídos.'
                    : 'Conclua todos os módulos para chegar aqui.',
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _moduloNoMapa(ModuloResumo m, Offset centro, double largura, bool atual) {
    final noEsquerda = centro.dx < largura / 2;
    final bloqueado = !m.desbloqueado;
    final concluido = m.percentual >= 100;
    final status = bloqueado
        ? 'Bloqueado'
        : concluido
            ? 'Concluído • revisar não soma pontos'
            : '${m.questoesAcertadas} de ${m.totalQuestoes} questões • ${m.percentual}%';

    return _parada(
      centro: centro,
      largura: largura,
      noEsquerda: noEsquerda,
      chave: atual ? _chaveAtual : null,
      destacar: atual,
      opaco: bloqueado,
      aoTocar: () => widget.aoTocar(m),
      semantica: 'Módulo ${m.ordem}: ${m.titulo}. $status',
      no: _NoModulo(modulo: m, atual: atual),
      titulo: m.titulo,
      detalhe: m.descricao,
      status: status,
    );
  }

  /// Nó + cartão de texto ao lado (voltado para o centro do mapa).
  /// Devolve dois widgets posicionados; só eles (não a área toda) respondem ao toque.
  List<Widget> _parada({
    required Offset centro,
    required double largura,
    required bool noEsquerda,
    required Widget no,
    required String titulo,
    required String detalhe,
    String? status,
    Key? chave,
    bool destacar = false,
    bool opaco = false,
    VoidCallback? aoTocar,
    String? semantica,
  }) {
    const meioNo = _raioNo + 8;
    const margem = 12.0;
    final espacoLivre = noEsquerda ? largura - centro.dx : centro.dx;
    final larguraCartao = math.min(280.0, espacoLivre - meioNo - margem - 4);
    final esquerdaCartao =
        noEsquerda ? centro.dx + meioNo + 4 : centro.dx - meioNo - 4 - larguraCartao;
    final alinhamento = noEsquerda ? TextAlign.left : TextAlign.right;
    final tema = Theme.of(context);

    Widget cartao = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: EixoLabCores.branco,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: destacar ? EixoLabCores.turquesa : EixoLabCores.borda,
          width: destacar ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: noEsquerda ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(
            titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: alinhamento,
            style: tema.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            detalhe,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: alinhamento,
            style: tema.textTheme.bodySmall,
          ),
          if (status != null) ...[
            const SizedBox(height: 4),
            Text(status, textAlign: alinhamento, style: tema.textTheme.labelSmall),
          ],
        ],
      ),
    );
    Widget noFinal = KeyedSubtree(key: chave, child: ExcludeSemantics(child: no));

    if (opaco) {
      cartao = Opacity(opacity: 0.6, child: cartao);
      noFinal = Opacity(opacity: 0.6, child: noFinal);
    }
    if (aoTocar != null) {
      cartao = Semantics(
        button: true,
        label: semantica,
        excludeSemantics: true,
        child: GestureDetector(onTap: aoTocar, child: cartao),
      );
      noFinal = GestureDetector(onTap: aoTocar, child: noFinal);
    }

    return [
      Positioned(left: centro.dx - 38, top: centro.dy - 38, child: noFinal),
      Positioned(
        left: esquerdaCartao,
        top: centro.dy - 66,
        width: larguraCartao,
        height: 132,
        child: Align(
          alignment: noEsquerda ? Alignment.centerLeft : Alignment.centerRight,
          child: cartao,
        ),
      ),
    ];
  }
}

/// Círculo de um módulo: cadeado, número (com anel de progresso) ou check.
class _NoModulo extends StatelessWidget {
  const _NoModulo({required this.modulo, required this.atual});

  final ModuloResumo modulo;
  final bool atual;

  @override
  Widget build(BuildContext context) {
    final bloqueado = !modulo.desbloqueado;
    final concluido = modulo.percentual >= 100;

    final Color fundo = concluido
        ? EixoLabCores.sucesso
        : bloqueado
            ? EixoLabCores.trilhaProgresso
            : atual
                ? EixoLabCores.turquesa
                : EixoLabCores.branco;
    final Color frente = concluido || atual
        ? EixoLabCores.branco
        : bloqueado
            ? EixoLabCores.textoSecundario
            : EixoLabCores.azul;

    final Widget conteudo = concluido
        ? Icon(Icons.check, color: frente, size: 30)
        : bloqueado
            ? Icon(Icons.lock_outline, color: frente, size: 26)
            : Text(
                '${modulo.ordem}',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: frente, fontWeight: FontWeight.w800),
              );

    return SizedBox(
      width: 76,
      height: 76,
      child: CustomPaint(
        painter: _AnelPainter(
          valor: bloqueado ? 0 : modulo.percentual / 100,
          cor: EixoLabCores.turquesa,
        ),
        child: Center(
          child: Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fundo,
              shape: BoxShape.circle,
              border: Border.all(
                color: bloqueado ? EixoLabCores.borda : EixoLabCores.azul,
                width: 2,
              ),
              boxShadow: atual
                  ? [
                      BoxShadow(
                        color: EixoLabCores.turquesa.withValues(alpha: 0.28),
                        spreadRadius: 5,
                      ),
                    ]
                  : null,
            ),
            child: conteudo,
          ),
        ),
      ),
    );
  }
}

/// Início e chegada.
class _NoEspecial extends StatelessWidget {
  const _NoEspecial({required this.icone, required this.ativo});

  final IconData icone;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final chegadaAtingida = icone == Icons.emoji_events && ativo;
    return SizedBox(
      width: 76,
      height: 76,
      child: Center(
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: chegadaAtingida
                ? EixoLabCores.ambar
                : ativo
                    ? EixoLabCores.azul
                    : EixoLabCores.trilhaProgresso,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icone,
            size: 26,
            color: chegadaAtingida
                ? EixoLabCores.azul
                : ativo
                    ? EixoLabCores.ambar
                    : EixoLabCores.textoSecundario,
          ),
        ),
      ),
    );
  }
}

/// Anel de progresso ao redor do círculo do módulo.
class _AnelPainter extends CustomPainter {
  _AnelPainter({required this.valor, required this.cor});

  final double valor;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final raio = size.shortestSide / 2 - 3;
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    pincel.color = EixoLabCores.trilhaProgresso;
    canvas.drawCircle(centro, raio, pincel);
    if (valor > 0) {
      pincel.color = cor;
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: raio),
        -math.pi / 2,
        2 * math.pi * valor.clamp(0, 1),
        false,
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(_AnelPainter antigo) => antigo.valor != valor || antigo.cor != cor;
}

/// Caminho sinuoso entre as paradas; trechos já liberados em turquesa.
class _CaminhoPainter extends CustomPainter {
  _CaminhoPainter({required this.pontos, required this.ativos});

  final List<Offset> pontos;
  final List<bool> ativos;

  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = EixoLabCores.trilhaProgresso;
    final ativo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = EixoLabCores.turquesa;

    for (var k = 0; k < pontos.length - 1; k++) {
      final a = pontos[k];
      final b = pontos[k + 1];
      final meio = (a.dy + b.dy) / 2;
      final trecho = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, meio, b.dx, meio, b.dx, b.dy);
      canvas.drawPath(trecho, ativos[k] ? ativo : base);
    }
  }

  @override
  bool shouldRepaint(_CaminhoPainter antigo) =>
      antigo.pontos != pontos || antigo.ativos != ativos;
}
