import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/perfil_screen.dart';
import '../state/progresso_state.dart';

/// Pontos e nível do aluno, sempre visíveis na barra superior. Tocar abre o perfil.
class PlacarPontos extends StatelessWidget {
  const PlacarPontos({super.key});

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProgressoState>().perfil;
    if (perfil == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: ActionChip(
        avatar: const Icon(Icons.star, size: 18),
        label: Text('Nível ${perfil.nivel} • ${perfil.pontos} pts'),
        tooltip: 'Ver perfil e conquistas',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PerfilScreen()),
        ),
      ),
    );
  }
}
