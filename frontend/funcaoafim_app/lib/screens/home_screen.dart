import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../state/progresso_state.dart';
import '../state/session_state.dart';
import '../widgets/barra_nivel.dart';
import '../widgets/eixolab_logo.dart';
import '../widgets/modulo_card.dart';
import '../widgets/placar_pontos.dart';
import 'modulo_screen.dart';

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
                    child: BarraNivel(perfil: perfil),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text('Escolha um módulo para continuar.',
                  style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              for (final m in modulos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ModuloCard(modulo: m, aoTocar: () => _abrir(m, modulos)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
