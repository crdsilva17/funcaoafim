import 'package:material_ui/material_ui.dart';

import '../theme/eixolab_cores.dart';

/// Informação ou orientação ao aluno (turquesa).
class CaixaInfo extends StatelessWidget {
  const CaixaInfo(this.mensagem, {super.key, this.icone = Icons.info_outline});

  final String mensagem;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EixoLabCores.turquesaClaro,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EixoLabCores.turquesa.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icone, color: EixoLabCores.turquesa),
          const SizedBox(width: 8),
          Expanded(child: Text(mensagem)),
        ],
      ),
    );
  }
}
