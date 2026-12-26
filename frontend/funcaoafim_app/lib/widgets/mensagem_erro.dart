import 'package:material_ui/material_ui.dart';

import '../theme/eixolab_cores.dart';

/// Faixa de erro exibida acima dos botões dos formulários.
class MensagemErro extends StatelessWidget {
  const MensagemErro(this.mensagem, {super.key});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EixoLabCores.erroClaro,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EixoLabCores.erro),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: EixoLabCores.erro),
          const SizedBox(width: 8),
          Expanded(
            child: Text(mensagem, style: const TextStyle(color: EixoLabCores.texto)),
          ),
        ],
      ),
    );
  }
}
