import 'package:material_ui/material_ui.dart';

/// Faixa de erro exibida acima dos botões dos formulários.
class MensagemErro extends StatelessWidget {
  const MensagemErro(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: cores.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(mensagem, style: TextStyle(color: cores.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}
