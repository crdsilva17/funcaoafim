import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/conteudo_api.dart';
import '../core/conteudo_revisao.dart';
import '../core/desafios_reta.dart';
import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../models/questao.dart';
import '../models/resposta_resultado.dart';
import '../state/progresso_state.dart';
import '../widgets/feedback_panel.dart';
import '../theme/eixolab_cores.dart';
import '../widgets/barra_progresso.dart';
import '../widgets/caixa_info.dart';
import '../widgets/celebracao_dialog.dart';
import '../widgets/mensagem_erro.dart';
import '../widgets/placar_pontos.dart';
import 'revisao_conteudo_screen.dart';
import '../widgets/resposta_multipla.dart';
import '../widgets/resposta_numerica.dart';
import '../widgets/resposta_reta.dart';
import '../widgets/indicador_botao.dart';

/// Percorre as questões de um módulo, uma por vez: responder, ver o feedback e avançar.
class ModuloScreen extends StatefulWidget {
  const ModuloScreen({super.key, required this.modulo, required this.temProximo});

  final ModuloResumo modulo;

  /// Se existe um módulo depois deste (muda a mensagem do resumo final).
  final bool temProximo;

  @override
  State<ModuloScreen> createState() => _ModuloScreenState();
}

class _ModuloScreenState extends State<ModuloScreen> {
  List<Questao>? _questoes;
  String? _erroCarregar;
  final Set<int> _acertadas = <int>{};

  int _indice = 0;
  bool _fim = false;

  /// Resposta montada pelo aluno (null = ainda não preencheu).
  String? _resposta;

  /// Muda a cada questão ou nova tentativa, para recriar o campo de resposta do zero.
  int _versaoEntrada = 0;
  bool _enviando = false;
  String? _erroEnvio;
  RespostaResultado? _resultado;

  late int _percentual;

  @override
  void initState() {
    super.initState();
    _percentual = widget.modulo.percentual;
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final questoes = await context.read<ConteudoApi>().questoes(widget.modulo.id);
      if (!mounted) return;
      setState(() {
        _questoes = questoes;
        _acertadas
          ..clear()
          ..addAll(questoes.where((q) => q.acertada).map((q) => q.id));
        final pendente = questoes.indexWhere((q) => !q.acertada);
        _indice = pendente == -1 ? 0 : pendente;
        _fim = false;
        if (questoes.isNotEmpty) _prepararQuestao();
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _erroCarregar = e.message);
    }
  }

  void _carregarDeNovo() {
    setState(() {
      _erroCarregar = null;
      _questoes = null;
    });
    _carregar();
  }

  /// Zera o estado de resposta para a questão atual.
  void _prepararQuestao() {
    final questao = _questoes![_indice];
    _resposta = questao.tipo == TipoQuestao.reta ? RespostaReta.respostaInicial : null;
    _resultado = null;
    _erroEnvio = null;
    _versaoEntrada++;
  }

  Future<void> _enviar() async {
    final resposta = _resposta;
    if (resposta == null || _enviando || _resultado != null) return;
    final questao = _questoes![_indice];
    final progresso = context.read<ProgressoState>();
    final percentualAntes = _percentual;
    final trilhaConcluidaAntes = progresso.trilhaConcluida;
    setState(() {
      _enviando = true;
      _erroEnvio = null;
    });
    try {
      final resultado = await context.read<ConteudoApi>().responder(questao.id, resposta);
      if (!mounted) return;
      setState(() {
        _resultado = resultado;
        _percentual = resultado.percentualModulo;
        if (resultado.correta) _acertadas.add(questao.id);
      });
      // Atualiza placar e trilha na hora, sem esperar o aluno voltar.
      await progresso.aplicarResultado(resultado);
      if (!mounted) return;
      unawaited(_celebrar(
        resultado,
        moduloNovo: percentualAntes < 100 && resultado.percentualModulo >= 100,
        trilhaNova: !trilhaConcluidaAntes && progresso.trilhaConcluida,
      ));
    } on ApiException catch (e) {
      if (mounted) setState(() => _erroEnvio = e.message);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  /// Diálogo de comemoração: só para fatos novos (módulo, trilha, nível, conquistas).
  Future<void> _celebrar(
    RespostaResultado r, {
    required bool moduloNovo,
    required bool trilhaNova,
  }) async {
    final itens = <ItemCelebracao>[
      if (moduloNovo)
        ItemCelebracao(Icons.flag, 'Você concluiu o módulo "${widget.modulo.titulo}".'),
      if (r.subiuDeNivel)
        ItemCelebracao(Icons.trending_up, 'Você subiu para o nível ${r.nivel}.'),
      for (final c in r.novasConquistas)
        ItemCelebracao(Icons.military_tech, 'Conquista desbloqueada: ${c.titulo}'),
    ];
    if (itens.isEmpty && !trilhaNova) return;
    await mostrarCelebracao(
      context,
      titulo: trilhaNova ? 'Trilha concluída!' : 'Parabéns!',
      mensagem: trilhaNova
          ? 'Você acertou todas as questões e chegou à pontuação final de '
              '${r.pontosTotais} pontos. Rever as questões não soma novos pontos.'
          : null,
      itens: itens,
    );
  }

  /// Abre a revisão do módulo; com [secao], já rola até o ponto relacionado à questão.
  void _abrirRevisao({String? secao, bool voltarParaQuestao = false}) {
    final conteudo = conteudoDoModulo(widget.modulo.id);
    if (conteudo == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RevisaoConteudoScreen(
        conteudo: conteudo,
        secaoDestaque: secao,
        voltarParaQuestao: voltarParaQuestao,
      ),
    ));
  }

  void _tentarDeNovo() => setState(_prepararQuestao);

  void _proxima() {
    setState(() {
      if (_indice < _questoes!.length - 1) {
        _indice++;
        _prepararQuestao();
      } else {
        _fim = true;
      }
    });
  }

  void _refazer() {
    setState(() {
      _fim = false;
      _indice = 0;
      _prepararQuestao();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.modulo.titulo),
        actions: [
          IconButton(
            tooltip: 'Ver o conteúdo deste módulo',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => _abrirRevisao(),
          ),
          const PlacarPontos(),
        ],
      ),
      body: _corpo(),
    );
  }

  Widget _corpo() {
    if (_erroCarregar != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_erroCarregar!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: _carregarDeNovo, child: const Text('Tentar de novo')),
            ],
          ),
        ),
      );
    }
    final questoes = _questoes;
    if (questoes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (questoes.isEmpty) {
      return const Center(child: Text('Este módulo ainda não tem questões.'));
    }
    if (_fim) {
      return _Resumo(
        percentual: _percentual,
        temProximo: widget.temProximo,
        trilhaConcluida: context.watch<ProgressoState>().trilhaConcluida,
        aoVoltar: () => Navigator.of(context).pop(),
        aoRefazer: _refazer,
      );
    }

    final questao = questoes[_indice];
    final respondida = _resultado != null;
    final ultima = _indice == questoes.length - 1;
    final revisao = _acertadas.contains(questao.id) && !respondida;
    final tema = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Text(
                  'Questão ${_indice + 1} de ${questoes.length}',
                  style: tema.textTheme.labelLarge,
                ),
                const Spacer(),
                Text(
                  revisao ? 'Revisão • sem pontos' : '${questao.pontos} pts',
                  style: tema.textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            BarraProgresso(valor: _percentual / 100),
            const SizedBox(height: 4),
            Text('Módulo: $_percentual% concluído', style: tema.textTheme.labelSmall),
            const SizedBox(height: 16),
            if (revisao) ...[
              const CaixaInfo('Você já acertou esta questão. Responder de novo não soma pontos.'),
              const SizedBox(height: 12),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(questao.enunciado, style: tema.textTheme.titleMedium),
              ),
            ),
            const SizedBox(height: 16),
            AbsorbPointer(
              absorbing: respondida || _enviando,
              child: _entrada(questao),
            ),
            const SizedBox(height: 16),
            if (_erroEnvio != null) ...[
              MensagemErro(_erroEnvio!),
              const SizedBox(height: 16),
            ],
            if (!respondida)
              FilledButton(
                onPressed: (_resposta == null || _enviando) ? null : _enviar,
                child: _enviando
                    ? const IndicadorBotao()
                    : const Text('Responder'),
              )
            else ...[
              FeedbackPanel(resultado: _resultado!),
              const SizedBox(height: 16),
              if (_resultado!.correta)
                FilledButton(
                  onPressed: _proxima,
                  child: Text(ultima ? 'Ver resultado' : 'Próxima questão'),
                )
              else ...[
                FilledButton(onPressed: _tentarDeNovo, child: const Text('Tentar de novo')),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _abrirRevisao(
                    secao: secaoDaQuestao[questao.id],
                    voltarParaQuestao: true,
                  ),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Revisar o conteúdo'),
                ),
                TextButton(
                  onPressed: _proxima,
                  child: Text(ultima ? 'Ver resultado' : 'Pular para a próxima'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _entrada(Questao questao) {
    final chave = ValueKey('${questao.id}-$_versaoEntrada');
    return switch (questao.tipo) {
      TipoQuestao.multiplaEscolha => RespostaMultipla(
          key: chave,
          opcoes: questao.opcoes,
          aoMudar: (valor) => setState(() => _resposta = valor),
        ),
      TipoQuestao.numerica => RespostaNumerica(
          key: chave,
          aoMudar: (valor) => setState(() => _resposta = valor),
          aoEnviar: _enviar,
        ),
      TipoQuestao.reta => RespostaReta(
          key: chave,
          desafio: desafiosDeReta[questao.id],
          aoMudar: (valor) => setState(() => _resposta = valor),
        ),
    };
  }
}

/// Tela final do módulo: percentual alcançado e o que fazer em seguida.
class _Resumo extends StatelessWidget {
  const _Resumo({
    required this.percentual,
    required this.temProximo,
    required this.trilhaConcluida,
    required this.aoVoltar,
    required this.aoRefazer,
  });

  final int percentual;
  final bool temProximo;
  final bool trilhaConcluida;
  final VoidCallback aoVoltar;
  final VoidCallback aoRefazer;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final meta = percentual >= percentualParaLiberar;
    final String mensagem;
    if (trilhaConcluida) {
      mensagem = 'Você concluiu toda a trilha. Parabéns! Sua pontuação é final: '
          'rever as questões não soma novos pontos.';
    } else if (!temProximo) {
      mensagem = percentual >= 100
          ? 'Você concluiu o último módulo da trilha. Parabéns!'
          : 'Acerte todas as questões para concluir o módulo.';
    } else {
      mensagem = meta
          ? 'O próximo módulo está liberado.'
          : 'Acerte pelo menos $percentualParaLiberar% para liberar o próximo módulo.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                meta || trilhaConcluida ? Icons.emoji_events : Icons.flag_outlined,
                size: 64,
                color: meta || trilhaConcluida ? EixoLabCores.ambar : tema.colorScheme.secondary,
              ),
              const SizedBox(height: 16),
              Text(
                'Você acertou $percentual% do módulo.',
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(mensagem, textAlign: TextAlign.center),
              if (percentual >= 100 && !trilhaConcluida) ...[
                const SizedBox(height: 8),
                Text(
                  'Rever as questões deste módulo não soma novos pontos.',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(onPressed: aoVoltar, child: const Text('Voltar à trilha')),
              TextButton(onPressed: aoRefazer, child: const Text('Rever as questões')),
            ],
          ),
        ),
      ),
    );
  }
}
