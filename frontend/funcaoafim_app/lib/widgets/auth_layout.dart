import 'package:material_ui/material_ui.dart';

/// Moldura comum das telas de login e cadastro: conteúdo centralizado e com largura máxima.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.child,
    this.mostrarVoltar = false,
  });

  final String titulo;
  final String subtitulo;
  final Widget child;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: mostrarVoltar ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.show_chart, size: 56, color: tema.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'Função Afim',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Text(titulo, style: tema.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    subtitulo,
                    style: tema.textTheme.bodyMedium
                        ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
