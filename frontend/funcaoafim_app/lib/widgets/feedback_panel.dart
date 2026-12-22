import 'package:material_ui/material_ui.dart';

import '../models/resposta_resultado.dart';

/// Painel mostrado depois de responder: acerto ou erro, feedback, pontos e conquistas.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({super.key, required this.resultado});

  final RespostaResultado resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final acertou = resultado.correta;
    final fundo = acertou ? cores.primaryContainer : cores.errorContainer;
    final texto = acertou ? cores.onPrimaryContainer : cores.onErrorContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(12)),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: texto),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(acertou ? Icons.check_circle : Icons.cancel_outlined, color: texto),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    acertou ? 'Correto!' : 'Ainda não',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold, color: texto),
                  ),
                ),
                if (resultado.pontosGanhos > 0)
                  Text(
                    '+${resultado.pontosGanhos} pts',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold, color: texto),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (!acertou) Text(resultado.feedback),
            if (acertou && resultado.explicacao != null) Text(resultado.explicacao!),
            if (acertou && resultado.pontosGanhos == 0) ...[
              const SizedBox(height: 8),
              const Text('Você já tinha acertado esta questão, então ela não soma pontos de novo.'),
            ],
            if (resultado.subiuDeNivel)
              _Destaque(Icons.trending_up, 'Você subiu para o nível ${resultado.nivel}!', texto),
            if (resultado.moduloConcluido)
              _Destaque(Icons.flag, 'Módulo concluído!', texto),
            for (final c in resultado.novasConquistas)
              _Destaque(Icons.emoji_events, 'Conquista: ${c.titulo}', texto),
          ],
        ),
      ),
    );
  }
}

class _Destaque extends StatelessWidget {
  const _Destaque(this.icone, this.texto, this.cor);

  final IconData icone;
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
