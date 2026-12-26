import 'package:material_ui/material_ui.dart';

import '../models/modulo_resumo.dart';

/// Cartão de um módulo na trilha: número, título, barra de progresso e cadeado se bloqueado.
class ModuloCard extends StatelessWidget {
  const ModuloCard({super.key, required this.modulo, required this.aoTocar});

  final ModuloResumo modulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final bloqueado = !modulo.desbloqueado;
    final concluido = modulo.percentual >= 100;

    final Widget icone = concluido
        ? const Icon(Icons.check)
        : bloqueado
            ? const Icon(Icons.lock_outline)
            : Text('${modulo.ordem}');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Opacity(
          opacity: bloqueado ? 0.55 : 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: concluido ? cores.primary : cores.primaryContainer,
                  foregroundColor: concluido ? cores.onPrimary : cores.onPrimaryContainer,
                  child: icone,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        modulo.titulo,
                        style: tema.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        modulo.descricao,
                        style: tema.textTheme.bodySmall
                            ?.copyWith(color: cores.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: modulo.percentual / 100,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bloqueado
                            ? 'Bloqueado'
                            : '${modulo.questoesAcertadas} de ${modulo.totalQuestoes} questões • ${modulo.percentual}%',
                        style: tema.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                if (!bloqueado) const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
