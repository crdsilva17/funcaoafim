import 'package:material_ui/material_ui.dart';

import '../models/resposta_resultado.dart';
import '../theme/eixolab_cores.dart';

/// Painel mostrado depois de responder: acerto ou erro, feedback, pontos e conquistas.
class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({super.key, required this.resultado});

  final RespostaResultado resultado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final acertou = resultado.correta;
    final fundo = acertou ? EixoLabCores.sucessoClaro : EixoLabCores.erroClaro;
    final cor = acertou ? EixoLabCores.sucesso : EixoLabCores.erro;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cor),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: EixoLabCores.texto),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(acertou ? Icons.check_circle : Icons.cancel_outlined, color: cor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    acertou ? 'Correto!' : 'Ainda não',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold, color: cor),
                  ),
                ),
                if (resultado.pontosGanhos > 0) _SeloPontos(resultado.pontosGanhos),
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
              _Destaque(Icons.trending_up, 'Você subiu para o nível ${resultado.nivel}!'),
            if (resultado.moduloConcluido && resultado.pontosGanhos > 0)
              _Destaque(Icons.flag, 'Módulo concluído!'),
            for (final c in resultado.novasConquistas)
              _Destaque(Icons.emoji_events, 'Conquista: ${c.titulo}'),
          ],
        ),
      ),
    );
  }
}

/// Pontos ganhos: âmbar, a cor das recompensas.
class _SeloPontos extends StatelessWidget {
  const _SeloPontos(this.pontos);

  final int pontos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: EixoLabCores.ambar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '+$pontos pts',
        style: const TextStyle(fontWeight: FontWeight.w700, color: EixoLabCores.texto),
      ),
    );
  }
}

/// Linha de destaque: nível, módulo concluído ou conquista (ícone âmbar sobre azul-escuro).
class _Destaque extends StatelessWidget {
  const _Destaque(this.icone, this.texto);

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: EixoLabCores.azul, shape: BoxShape.circle),
            child: Icon(icone, color: EixoLabCores.ambar, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
