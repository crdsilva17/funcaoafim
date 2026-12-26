import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/conteudo_api.dart';
import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../state/session_state.dart';
import '../widgets/modulo_card.dart';
import 'modulo_screen.dart';

/// Trilha de módulos: tela inicial depois do login.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<ModuloResumo>> _modulos;

  @override
  void initState() {
    super.initState();
    _modulos = _carregar();
  }

  Future<List<ModuloResumo>> _carregar() => context.read<ConteudoApi>().modulos();

  void _recarregar() => setState(() => _modulos = _carregar());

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
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ModuloScreen(
        modulo: modulo,
        temProximo: modulo.id != todos.last.id,
      ),
    ));
    // Ao voltar, o progresso pode ter mudado.
    if (mounted) _recarregar();
  }

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessionState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trilha de função afim'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: sessao.sair,
          ),
        ],
      ),
      body: FutureBuilder<List<ModuloResumo>>(
        future: _modulos,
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
                    FilledButton(
                      onPressed: _recarregar,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            );
          }
          final modulos = snapshot.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Olá, ${sessao.nome ?? ''}!',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Escolha um módulo para continuar.'),
                  const SizedBox(height: 16),
                  for (final m in modulos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ModuloCard(modulo: m, aoTocar: () => _abrir(m, modulos)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
