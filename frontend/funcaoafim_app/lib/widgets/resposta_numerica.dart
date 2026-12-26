import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Campo de resposta numérica. Aceita vírgula e fração (ex.: 3, -2,5, 1/2).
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

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controlador,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.\-−/ ]'))],
      decoration: const InputDecoration(
        labelText: 'Sua resposta',
        helperText: 'Pode usar vírgula e fração. Ex.: 3, -2,5 ou 1/2',
        border: OutlineInputBorder(),
      ),
      onChanged: (texto) {
        final limpo = texto.trim();
        widget.aoMudar(limpo.isEmpty ? null : limpo);
      },
      onSubmitted: (_) => widget.aoEnviar(),
    );
  }
}
