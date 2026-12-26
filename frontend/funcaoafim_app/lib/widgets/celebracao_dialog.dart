import 'package:material_ui/material_ui.dart';

import '../theme/eixolab_cores.dart';

/// Uma linha do diálogo de comemoração (módulo concluído, nível, conquista).
class ItemCelebracao {
  const ItemCelebracao(this.icone, this.texto);

  final IconData icone;
  final String texto;
}

/// Mostra o diálogo de comemoração e espera o aluno tocar em "Continuar".
Future<void> mostrarCelebracao(
  BuildContext context, {
  required String titulo,
  String? mensagem,
  required List<ItemCelebracao> itens,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CelebracaoDialog(titulo: titulo, mensagem: mensagem, itens: itens),
  );
}

class _CelebracaoDialog extends StatelessWidget {
  const _CelebracaoDialog({required this.titulo, required this.mensagem, required this.itens});

  final String titulo;
  final String? mensagem;
  final List<ItemCelebracao> itens;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Dialog(
      backgroundColor: EixoLabCores.branco,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutBack,
                  builder: (context, escala, filho) =>
                      Transform.scale(scale: escala, child: filho),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: EixoLabCores.azul,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events, color: EixoLabCores.ambar, size: 44),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(titulo, textAlign: TextAlign.center, style: tema.textTheme.headlineSmall),
              if (mensagem != null) ...[
                const SizedBox(height: 8),
                Text(mensagem!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 16),
              for (final item in itens)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(item.icone, color: EixoLabCores.turquesa, size: 22),
                      const SizedBox(width: 12),
                      Expanded(child: Text(item.texto, style: tema.textTheme.titleSmall)),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
