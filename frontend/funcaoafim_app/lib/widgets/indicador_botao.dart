import 'package:material_ui/material_ui.dart';

import '../theme/eixolab_cores.dart';

/// Indicador de carregamento para dentro de botões turquesa.
class IndicadorBotao extends StatelessWidget {
  const IndicadorBotao({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 22,
      width: 22,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: EixoLabCores.branco),
    );
  }
}
