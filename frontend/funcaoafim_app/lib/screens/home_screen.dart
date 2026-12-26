import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../state/progresso_state.dart';
import '../state/session_state.dart';
import '../widgets/barra_nivel.dart';
import '../theme/eixolab_cores.dart';
import '../widgets/eixolab_logo.dart';
import '../widgets/mapa_conhecimento.dart';
import '../widgets/placar_pontos.dart';
import 'modulo_screen.dart';
import 'revisao_screen.dart';

/// Trilha de módulos: tela inicial depois do login.
///
/// Os dados vêm do [ProgressoState], que é atualizado a cada resposta enviada;
/// por isso a trilha e o placar ficam corretos ao voltar de um módulo.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Depois do primeiro quadro, para não notificar ouvintes durante a construção.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProgressoState>().carregar();
    });
  }

  Future<void> _abrir(ModuloResumo modulo, List<ModuloResumo> todos) async {
    if (!modulo.desbloqueado) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
              'Acerte pelo menos $percentualParaLiberar% do módulo anterior para liberar "${modulo.titulo}".'),
        ));
      return;
    }
    final progresso = context.read<ProgressoState>();
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ModuloScreen(
        modulo: modulo,
        temProximo: modulo.id != todos.last.id,
      ),
    ));
    // Garantia extra: ao voltar, confirma o progresso com o servidor (sem piscar a tela).
    progresso.carregar(silencioso: true);
  }

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessionState>();
    final progresso = context.watch<ProgressoState>();

    return Scaffold(
      appBar: AppBar(
        title: const LogoEixoLab(tamanhoSimbolo: 34, fundoEscuro: true),
        actions: [
          IconButton(
            tooltip: 'Revisar conteúdo',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RevisaoScreen()),
            ),
          ),
          const PlacarPontos(),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: sessao.sair,
          ),
        ],
      ),
      body: _corpo(context, sessao, progresso),
    );
  }

  Widget _corpo(BuildContext context, SessionState sessao, ProgressoState progresso) {
    final modulos = progresso.modulos;

    if (modulos == null) {
      if (progresso.erro != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(progresso.erro!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: progresso.carregar,
                  child: const Text('Tentar de novo'),
                ),
              ],
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final perfil = progresso.perfil;
    final concluida = progresso.trilhaConcluida;
    return RefreshIndicator(
      onRefresh: progresso.carregar,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Olá, ${sessao.nome ?? ''}!',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall,
              ),
              const SizedBox(height: 12),
              if (perfil != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: BarraNivel(perfil: perfil, concluida: concluida),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (concluida) ...[
                _TrilhaConcluida(pontos: perfil?.pontos, nivel: perfil?.nivel),
                const SizedBox(height: 16),
              ] else
                Text('Escolha uma parada do mapa para continuar.',
                    style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              const _CartaoRevisao(),
              const SizedBox(height: 8),
              MapaConhecimento(
                modulos: modulos,
                trilhaConcluida: concluida,
                aoTocar: (m) => _abrir(m, modulos),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aviso de que não há mais pontos a ganhar: a trilha toda foi concluída.
class _TrilhaConcluida extends StatelessWidget {
  const _TrilhaConcluida({required this.pontos, required this.nivel});

  final int? pontos;
  final int? nivel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: EixoLabCores.azul,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: EixoLabCores.ambar, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trilha concluída!',
                  style: tema.textTheme.titleLarge?.copyWith(color: EixoLabCores.branco),
                ),
                const SizedBox(height: 4),
                Text(
                  'Você acertou todas as questões'
                  '${pontos != null ? ' e fez $pontos pontos (nível $nivel)' : ''}. '
                  'Pode rever os módulos quando quiser, mas a pontuação não aumenta mais.',
                  style: tema.textTheme.bodyMedium?.copyWith(color: EixoLabCores.branco),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Atalho para a revisão do conteúdo, antes de começar ou a qualquer momento.
class _CartaoRevisao extends StatelessWidget {
  const _CartaoRevisao();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const CircleAvatar(child: Icon(Icons.menu_book_outlined)),
        title: const Text('Relembre o conteúdo'),
        subtitle: const Text('O que é função afim, com exemplos e gráficos.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RevisaoScreen()),
        ),
      ),
    );
  }
}
