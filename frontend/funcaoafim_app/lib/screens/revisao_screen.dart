import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/conteudo_api.dart';
import '../models/revisao.dart';
import 'revisao_conteudo_screen.dart';

/// Índice da revisão: visão geral da função afim e um tópico por módulo (vindos do servidor).
class RevisaoScreen extends StatefulWidget {
  const RevisaoScreen({super.key});

  @override
  State<RevisaoScreen> createState() => _RevisaoScreenState();
}

class _RevisaoScreenState extends State<RevisaoScreen> {
  late Future<IndiceRevisao> _indice;

  @override
  void initState() {
    super.initState();
    _indice = context.read<ConteudoApi>().revisaoIndice();
  }

  void _tentarDeNovo() {
    setState(() {
      _indice = context.read<ConteudoApi>().revisaoIndice();
    });
  }

  void _abrir(ResumoRevisao topico) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RevisaoConteudoScreen(moduloId: topico.id, titulo: topico.titulo),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Revisar conteúdo')),
      body: FutureBuilder<IndiceRevisao>(
        future: _indice,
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
          final indice = snapshot.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Relembre a função afim', style: tema.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  const Text('Comece pela visão geral ou escolha o módulo que quer revisar.'),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: const CircleAvatar(child: Icon(Icons.menu_book_outlined)),
                      title: Text(indice.visaoGeral.titulo),
                      subtitle: Text(indice.visaoGeral.resumo),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _abrir(indice.visaoGeral),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Por módulo', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final m in indice.modulos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: CircleAvatar(child: Text('${m.id}')),
                          title: Text(m.titulo),
                          subtitle: Text(m.resumo),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _abrir(m),
                        ),
                      ),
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
