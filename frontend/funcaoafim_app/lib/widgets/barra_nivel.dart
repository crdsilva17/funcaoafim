import 'package:material_ui/material_ui.dart';

import '../core/regras.dart';
import '../theme/eixolab_cores.dart';
import 'barra_progresso.dart';
import '../models/perfil.dart';

/// Barra de progresso até o próximo nível ("faltam X pontos").
class BarraNivel extends StatelessWidget {
  const BarraNivel({super.key, required this.perfil, this.concluida = false});

  final Perfil perfil;

  /// Trilha concluída: mostra a pontuação final em vez de "faltam X pontos".
  final bool concluida;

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
        BarraProgresso(
          valor: concluida ? 1 : feitos / pontosPorNivel,
          altura: 10,
        ),
        const SizedBox(height: 4),
        Text(
          concluida
              ? 'Pontuação final: você acertou todas as questões.'
              : 'Faltam ${perfil.pontosParaProximoNivel} pontos para o nível ${perfil.nivel + 1}',
          style: tema.textTheme.labelSmall,
        ),
      ],
    );
  }
}
