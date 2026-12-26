import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/conteudo_api.dart';
import '../models/conquista.dart';
import '../state/progresso_state.dart';
import '../widgets/barra_nivel.dart';

/// Perfil do aluno: pontos, nível, questões acertadas e conquistas.
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late Future<List<Conquista>> _conquistas;

  @override
  void initState() {
    super.initState();
    _conquistas = context.read<ConteudoApi>().conquistas();
    // Atualiza o perfil em segundo plano ao abrir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProgressoState>().carregar(silencioso: true);
    });
  }

  void _recarregarConquistas() {
    setState(() => _conquistas = context.read<ConteudoApi>().conquistas());
  }

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProgressoState>().perfil;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Meu perfil')),
      body: perfil == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(perfil.nome,
                        style: tema.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text(perfil.email, style: tema.textTheme.bodySmall),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BarraNivel(perfil: perfil),
                            const SizedBox(height: 16),
                            Text(
                              'Questões acertadas: ${perfil.questoesAcertadas} de ${perfil.totalQuestoes}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FutureBuilder<List<Conquista>>(
                      future: _conquistas,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return Column(
                            children: [
                              Text('${snapshot.error}', textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: _recarregarConquistas,
                                child: const Text('Tentar de novo'),
                              ),
                            ],
                          );
                        }
                        final lista = snapshot.data!;
                        final obtidas = lista.where((c) => c.conquistada).length;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Conquistas ($obtidas de ${lista.length})',
                                style: tema.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            for (final c in lista) _ConquistaTile(conquista: c),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ConquistaTile extends StatelessWidget {
  const _ConquistaTile({required this.conquista});

  final Conquista conquista;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ok = conquista.conquistada;
    return Opacity(
      opacity: ok ? 1 : 0.55,
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: ok ? cores.primary : cores.surfaceContainerHighest,
            foregroundColor: ok ? cores.onPrimary : cores.onSurfaceVariant,
            child: Icon(ok ? Icons.emoji_events : Icons.lock_outline),
          ),
          title: Text(conquista.titulo),
          subtitle: Text(conquista.descricao),
        ),
      ),
    );
  }
}
