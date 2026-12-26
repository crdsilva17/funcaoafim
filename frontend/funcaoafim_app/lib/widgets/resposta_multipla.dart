import 'package:material_ui/material_ui.dart';

/// Alternativas de múltipla escolha. A resposta enviada é o índice (começando em 0), como texto.
class RespostaMultipla extends StatefulWidget {
  const RespostaMultipla({super.key, required this.opcoes, required this.aoMudar});

  final List<String> opcoes;
  final ValueChanged<String?> aoMudar;

  @override
  State<RespostaMultipla> createState() => _RespostaMultiplaState();
}

class _RespostaMultiplaState extends State<RespostaMultipla> {
  int? _selecionada;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.opcoes.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Alternativa(
              letra: String.fromCharCode(65 + i),
              texto: widget.opcoes[i],
              selecionada: _selecionada == i,
              aoTocar: () {
                setState(() => _selecionada = i);
                widget.aoMudar('$i');
              },
            ),
          ),
      ],
    );
  }
}

class _Alternativa extends StatelessWidget {
  const _Alternativa({
    required this.letra,
    required this.texto,
    required this.selecionada,
    required this.aoTocar,
  });

  final String letra;
  final String texto;
  final bool selecionada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selecionada ? cores.primary : cores.outlineVariant,
        width: selecionada ? 2 : 1,
      ),
    );
    return Semantics(
      button: true,
      selected: selecionada,
      child: Material(
        color: selecionada ? cores.primaryContainer : cores.surface,
        shape: forma,
        child: InkWell(
          customBorder: forma,
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: selecionada ? cores.primary : cores.secondaryContainer,
                  foregroundColor: selecionada ? cores.onPrimary : cores.secondary,
                  child: Text(letra),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(texto)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
