import 'package:material_ui/material_ui.dart';

/// Barra de progresso (turquesa sobre cinza-claro) que anima suavemente quando o valor muda.
class BarraProgresso extends StatelessWidget {
  const BarraProgresso({super.key, required this.valor, this.altura = 8});

  /// 0 a 1.
  final double valor;
  final double altura;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(altura / 2),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: valor.clamp(0, 1).toDouble()),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LinearProgressIndicator(value: v, minHeight: altura),
      ),
    );
  }
}
