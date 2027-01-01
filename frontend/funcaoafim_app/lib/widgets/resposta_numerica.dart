import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Campo de resposta numérica. Aceita vírgula e fração (ex.: 3, -2,5, 1/2).
///
/// Em muitos celulares o teclado numérico não tem o sinal de menos nem a barra,
/// então o campo traz dois botões de apoio: "+/−" (inverte o sinal) e "/" (fração).
class RespostaNumerica extends StatefulWidget {
  const RespostaNumerica({super.key, required this.aoMudar, required this.aoEnviar});

  final ValueChanged<String?> aoMudar;
  final VoidCallback aoEnviar;

  @override
  State<RespostaNumerica> createState() => _RespostaNumericaState();
}

class _RespostaNumericaState extends State<RespostaNumerica> {
  final _controlador = TextEditingController();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _definirTexto(String texto) {
    _controlador.value = TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
    final limpo = texto.trim();
    widget.aoMudar(limpo.isEmpty ? null : limpo);
  }

  /// Liga/desliga o sinal de menos no início do texto.
  void _inverterSinal() {
    final texto = _controlador.text.trim();
    if (texto.startsWith('-') || texto.startsWith('−')) {
      _definirTexto(texto.substring(1));
    } else {
      _definirTexto('-$texto');
    }
  }

  /// Acrescenta a barra de fração (no máximo uma, e só depois de algum número).
  void _inserirBarra() {
    final texto = _controlador.text.trim();
    final temNumero = RegExp(r'[0-9]').hasMatch(texto);
    if (!temNumero || texto.contains('/')) return;
    _definirTexto('$texto/');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controlador,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.\-−/ ]'))],
          decoration: const InputDecoration(
            labelText: 'Sua resposta',
            helperText: 'Pode usar vírgula e fração. Ex.: 3, -2,5 ou 1/2',
          ),
          onChanged: (texto) {
            final limpo = texto.trim();
            widget.aoMudar(limpo.isEmpty ? null : limpo);
          },
          onSubmitted: (_) => widget.aoEnviar(),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              key: const Key('botao-sinal'),
              onPressed: _inverterSinal,
              child: const Text('+/−  sinal'),
            ),
            OutlinedButton(
              key: const Key('botao-barra'),
              onPressed: _inserirBarra,
              child: const Text('/  fração'),
            ),
          ],
        ),
      ],
    );
  }
}
