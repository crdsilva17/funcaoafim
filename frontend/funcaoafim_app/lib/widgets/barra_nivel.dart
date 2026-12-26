import 'package:material_ui/material_ui.dart';

import '../core/regras.dart';
import '../theme/eixolab_cores.dart';
import '../models/perfil.dart';

/// Barra de progresso até o próximo nível ("faltam X pontos").
class BarraNivel extends StatelessWidget {
  const BarraNivel({super.key, required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final feitos = pontosPorNivel - perfil.pontosParaProximoNivel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Nível ${perfil.nivel}', style: tema.textTheme.titleMedium),
            const Spacer(),
            const Icon(Icons.star, color: EixoLabCores.ambar, size: 20),
            const SizedBox(width: 4),
            Text('${perfil.pontos} pts', style: tema.textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: feitos / pontosPorNivel, minHeight: 10),
        ),
        const SizedBox(height: 4),
        Text(
          'Faltam ${perfil.pontosParaProximoNivel} pontos para o nível ${perfil.nivel + 1}',
          style: tema.textTheme.labelSmall,
        ),
      ],
    );
  }
}
