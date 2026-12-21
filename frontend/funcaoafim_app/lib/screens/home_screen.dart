import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../models/modulo_resumo.dart';
import '../state/session_state.dart';

/// Tela inicial PROVISÓRIA: confirma que login + token + API funcionam de ponta a ponta.
/// Na etapa 7 ela é substituída pela trilha de módulos de verdade.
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

  Future<List<ModuloResumo>> _carregar() async {
    final json = await context.read<ApiClient>().get('/api/modulos') as List<dynamic>;
    return json.map((e) => ModuloResumo.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessionState>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${sessao.nome ?? ''}!'),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() => _modulos = _carregar()),
                    child: const Text('Tentar de novo'),
                  ),
                ],
              ),
            );
          }
          final modulos = snapshot.data!;
          return ListView.separated(
            itemCount: modulos.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final m = modulos[i];
              return ListTile(
                leading: CircleAvatar(child: Text('${m.ordem}')),
                title: Text(m.titulo),
                subtitle: Text(
                    '${m.questoesAcertadas}/${m.totalQuestoes} questões • ${m.percentual}%'),
                trailing: m.desbloqueado ? null : const Icon(Icons.lock_outline),
              );
            },
          );
        },
      ),
    );
  }
}
