import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/perfil_screen.dart';
import '../state/progresso_state.dart';

/// Pontos e nível do aluno, sempre visíveis na barra superior. Tocar abre o perfil.
/// Com a trilha concluída, o ícone vira um troféu (a pontuação não cresce mais).
class PlacarPontos extends StatelessWidget {
  const PlacarPontos({super.key});

  @override
  Widget build(BuildContext context) {
    final progresso = context.watch<ProgressoState>();
    final perfil = progresso.perfil;
    if (perfil == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: ActionChip(
        avatar: Icon(progresso.trilhaConcluida ? Icons.emoji_events : Icons.star, size: 18),
        label: TweenAnimationBuilder<int>(
          tween: IntTween(end: perfil.pontos),
          duration: const Duration(milliseconds: 600),
          builder: (context, pontos, _) => Text('Nível ${perfil.nivel} • $pontos pts'),
        ),
        tooltip: 'Ver perfil e conquistas',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PerfilScreen()),
        ),
      ),
    );
  }
}
