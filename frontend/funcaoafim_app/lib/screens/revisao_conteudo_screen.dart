import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/conteudo_api.dart';
import '../models/revisao.dart';
import '../theme/eixolab_cores.dart';
import '../widgets/caixa_info.dart';
import '../widgets/grafico_reta.dart';

/// Conteúdo de revisão de um módulo (ou a visão geral, com [moduloId] 0), carregado do servidor.
///
/// Com [secaoDestaque], rola até a seção e a marca como "relacionada à questão".
/// Com [voltarParaQuestao], mostra um botão para retomar a questão que o aluno estava fazendo.
class RevisaoConteudoScreen extends StatefulWidget {
  const RevisaoConteudoScreen({
    super.key,
    required this.moduloId,
    this.titulo,
    this.secaoDestaque,
    this.voltarParaQuestao = false,
  });

  final int moduloId;

  /// Título provisório da barra enquanto o conteúdo carrega.
  final String? titulo;
  final String? secaoDestaque;
  final bool voltarParaQuestao;

  @override
  State<RevisaoConteudoScreen> createState() => _RevisaoConteudoScreenState();
}

class _RevisaoConteudoScreenState extends State<RevisaoConteudoScreen> {
  final GlobalKey _chaveDestaque = GlobalKey();
  late Future<ConteudoRevisao> _conteudo;
  bool _rolou = false;

  @override
  void initState() {
    super.initState();
    _conteudo = _carregar();
  }

  Future<ConteudoRevisao> _carregar() => context.read<ConteudoApi>().revisao(widget.moduloId);

  void _tentarDeNovo() {
    setState(() {
      _conteudo = _carregar();
    });
  }

  /// Depois de montar o conteúdo, leva a tela até a seção relacionada (uma vez só).
  void _rolarParaDestaque() {
    if (_rolou || widget.secaoDestaque == null) return;
    _rolou = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final contexto = _chaveDestaque.currentContext;
      if (mounted && contexto != null) {
        Scrollable.ensureVisible(
          contexto,
          alignment: 0.05,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.moduloId == 0
            ? 'Revisão'
            : 'Revisão${widget.titulo != null ? ': ${widget.titulo}' : ''}'),
      ),
      // Botão fixo: o aluno volta à questão de qualquer ponto da leitura.
      bottomNavigationBar: widget.voltarParaQuestao
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Voltar para a questão'),
                ),
              ),
            )
          : null,
      body: FutureBuilder<ConteudoRevisao>(
        future: _conteudo,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _tentarDeNovo, child: const Text('Tentar de novo')),
                  ],
                ),
              ),
            );
          }
          _rolarParaDestaque();
          return _corpo(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _corpo(BuildContext context, ConteudoRevisao c) {
    final tema = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (c.moduloId != 0) Text('Módulo ${c.moduloId}', style: tema.textTheme.labelLarge),
            Text(c.titulo, style: tema.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(c.resumo, style: tema.textTheme.bodyMedium),
            const SizedBox(height: 16),
            for (final secao in c.secoes)
              _Secao(
                key: secao.id == widget.secaoDestaque ? _chaveDestaque : null,
                secao: secao,
                destacada: secao.id == widget.secaoDestaque,
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao({super.key, required this.secao, required this.destacada});

  final SecaoRevisao secao;
  final bool destacada;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: EixoLabCores.branco,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: destacada ? EixoLabCores.turquesa : EixoLabCores.borda,
            width: destacada ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (destacada) ...[
              Row(
                children: [
                  const Icon(Icons.bookmark, color: EixoLabCores.turquesa, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Relacionado à questão',
                    style: tema.textTheme.labelLarge?.copyWith(color: EixoLabCores.turquesa),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Text(secao.titulo, style: tema.textTheme.titleLarge),
            for (final bloco in secao.blocos)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _Bloco(bloco),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bloco extends StatelessWidget {
  const _Bloco(this.bloco);

  final BlocoRevisao bloco;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    switch (bloco.tipo) {
      case TipoBloco.texto:
        return Text(bloco.texto!, style: tema.textTheme.bodyLarge?.copyWith(height: 1.45));
      case TipoBloco.formula:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: EixoLabCores.turquesaClaro,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            bloco.texto!,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      case TipoBloco.exemplo:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: EixoLabCores.fundo,
            borderRadius: BorderRadius.circular(12),
            border: const Border(left: BorderSide(color: EixoLabCores.azul, width: 4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Exemplo', style: tema.textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(bloco.titulo!, style: tema.textTheme.titleSmall),
              const SizedBox(height: 6),
              Text(bloco.texto!, style: tema.textTheme.bodyLarge?.copyWith(height: 1.45)),
            ],
          ),
        );
      case TipoBloco.dica:
        return CaixaInfo(bloco.texto!, icone: Icons.lightbulb_outline);
      case TipoBloco.grafico:
        return Semantics(
          label: 'Gráfico de uma reta com a = ${bloco.a} e b = ${bloco.b}',
          child: GraficoReta(a: bloco.a!, b: bloco.b!, desafio: null),
        );
    }
  }
}
