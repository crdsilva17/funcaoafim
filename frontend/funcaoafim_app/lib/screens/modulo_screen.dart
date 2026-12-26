import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/conteudo_api.dart';
import '../core/desafios_reta.dart';
import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../models/questao.dart';
import '../models/resposta_resultado.dart';
import '../widgets/feedback_panel.dart';
import '../widgets/mensagem_erro.dart';
import '../widgets/resposta_multipla.dart';
import '../widgets/resposta_numerica.dart';
import '../widgets/resposta_reta.dart';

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
  int? _pontosTotais;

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
        _pontosTotais = resultado.pontosTotais;
        if (resultado.correta) _acertadas.add(questao.id);
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _erroEnvio = e.message);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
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
          if (_pontosTotais != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.star, size: 18),
                  label: Text('$_pontosTotais pts'),
                ),
              ),
            ),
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
                Text('${questao.pontos} pts', style: tema.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: _percentual / 100, minHeight: 8),
            ),
            const SizedBox(height: 4),
            Text('Módulo: $_percentual% concluído', style: tema.textTheme.labelSmall),
            const SizedBox(height: 16),
            if (revisao) ...[
              const Text('Você já acertou esta questão. Responder de novo não soma pontos.'),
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
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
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
    required this.aoVoltar,
    required this.aoRefazer,
  });

  final int percentual;
  final bool temProximo;
  final VoidCallback aoVoltar;
  final VoidCallback aoRefazer;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final meta = percentual >= percentualParaLiberar;
    final String mensagem;
    if (!temProximo) {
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
                meta ? Icons.emoji_events : Icons.flag_outlined,
                size: 64,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Você acertou $percentual% do módulo.',
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(mensagem, textAlign: TextAlign.center),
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
