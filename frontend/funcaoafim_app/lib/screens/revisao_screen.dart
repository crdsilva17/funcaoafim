import 'package:material_ui/material_ui.dart';

import '../core/conteudo_revisao.dart';
import 'revisao_conteudo_screen.dart';

/// Índice da revisão: visão geral da função afim e um tópico por módulo.
class RevisaoScreen extends StatelessWidget {
  const RevisaoScreen({super.key});

  void _abrir(BuildContext context, ConteudoRevisao conteudo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RevisaoConteudoScreen(conteudo: conteudo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Revisar conteúdo')),
      body: Center(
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
                  title: Text(visaoGeral.titulo),
                  subtitle: Text(visaoGeral.resumo),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _abrir(context, visaoGeral),
                ),
              ),
              const SizedBox(height: 24),
              Text('Por módulo', style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final c in conteudosDosModulos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: CircleAvatar(child: Text('${c.moduloId}')),
                      title: Text(c.titulo),
                      subtitle: Text(c.resumo),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _abrir(context, c),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
