import 'package:material_ui/material_ui.dart';

import 'eixolab_cores.dart';

/// Espaçamentos e raios padrão.
class EixoLabMedidas {
  const EixoLabMedidas._();

  static const double raioBotao = 12;
  static const double raioCartao = 16;
  static const double raioCampo = 12;
  static const double alturaBotao = 52;
  static const double larguraMaximaConteudo = 640;
}

/// Tema global do app (Design System EixoLab).
class EixoLabTema {
  const EixoLabTema._();

  static const String fonte = 'Roboto';

  static ThemeData claro() {
    const esquema = ColorScheme(
      brightness: Brightness.light,
      primary: EixoLabCores.turquesa,
      onPrimary: EixoLabCores.branco,
      primaryContainer: EixoLabCores.turquesaClaro,
      onPrimaryContainer: EixoLabCores.azul,
      secondary: EixoLabCores.azul,
      onSecondary: EixoLabCores.branco,
      secondaryContainer: EixoLabCores.azulClaro,
      onSecondaryContainer: EixoLabCores.azul,
      tertiary: EixoLabCores.ambar,
      onTertiary: EixoLabCores.texto,
      tertiaryContainer: EixoLabCores.ambarClaro,
      onTertiaryContainer: EixoLabCores.texto,
      error: EixoLabCores.erro,
      onError: EixoLabCores.branco,
      errorContainer: EixoLabCores.erroClaro,
      onErrorContainer: EixoLabCores.texto,
      surface: EixoLabCores.branco,
      onSurface: EixoLabCores.texto,
      onSurfaceVariant: EixoLabCores.textoSecundario,
      outline: EixoLabCores.borda,
      outlineVariant: EixoLabCores.borda,
      surfaceContainerHighest: EixoLabCores.trilhaProgresso,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: esquema,
      fontFamily: fonte,
    );

    final textos = _textos(base.textTheme);
    final formaBotao = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(EixoLabMedidas.raioBotao),
    );
    const tamanhoBotao = Size.fromHeight(EixoLabMedidas.alturaBotao);

    OutlineInputBorder borda(Color cor, [double largura = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(EixoLabMedidas.raioCampo),
          borderSide: BorderSide(color: cor, width: largura),
        );

    return base.copyWith(
      scaffoldBackgroundColor: EixoLabCores.fundo,
      textTheme: textos,
      appBarTheme: AppBarThemeData(
        backgroundColor: EixoLabCores.azul,
        foregroundColor: EixoLabCores.branco,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textos.titleLarge?.copyWith(color: EixoLabCores.branco),
        iconTheme: const IconThemeData(color: EixoLabCores.branco),
        actionsIconTheme: const IconThemeData(color: EixoLabCores.branco),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: EixoLabCores.turquesa,
          foregroundColor: EixoLabCores.branco,
          disabledBackgroundColor: EixoLabCores.trilhaProgresso,
          disabledForegroundColor: EixoLabCores.textoSecundario,
          minimumSize: tamanhoBotao,
          shape: formaBotao,
          textStyle: textos.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: EixoLabCores.turquesa,
          minimumSize: tamanhoBotao,
          shape: formaBotao,
          side: const BorderSide(color: EixoLabCores.turquesa),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: EixoLabCores.turquesa,
          minimumSize: const Size(48, 48),
          shape: formaBotao,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      cardTheme: CardThemeData(
        color: EixoLabCores.branco,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: EixoLabCores.azul.withValues(alpha: 0.25),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EixoLabMedidas.raioCartao),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: EixoLabCores.branco,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: borda(EixoLabCores.borda),
        enabledBorder: borda(EixoLabCores.borda),
        focusedBorder: borda(EixoLabCores.turquesa, 2),
        errorBorder: borda(EixoLabCores.erro),
        focusedErrorBorder: borda(EixoLabCores.erro, 2),
        floatingLabelStyle: const TextStyle(color: EixoLabCores.turquesa),
        prefixIconColor: EixoLabCores.textoSecundario,
        suffixIconColor: EixoLabCores.textoSecundario,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: EixoLabCores.turquesa,
        linearTrackColor: EixoLabCores.trilhaProgresso,
        circularTrackColor: Colors.transparent,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: EixoLabCores.ambar,
        labelStyle: textos.labelLarge?.copyWith(
          color: EixoLabCores.texto,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: EixoLabCores.texto, size: 18),
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: EixoLabCores.turquesa,
        inactiveTrackColor: EixoLabCores.trilhaProgresso,
        thumbColor: EixoLabCores.turquesa,
        overlayColor: EixoLabCores.turquesa.withValues(alpha: 0.12),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EixoLabCores.azul,
        contentTextStyle: textos.bodyMedium?.copyWith(color: EixoLabCores.branco),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: EixoLabCores.borda),
    );
  }

  /// Escala tipográfica: títulos 24–28, seções 18–22, subtítulos 16–18, texto 14–16, apoio 12–13.
  static TextTheme _textos(TextTheme t) {
    TextStyle? estilo(TextStyle? base, double tamanho, FontWeight peso, Color cor) =>
        base?.copyWith(fontSize: tamanho, fontWeight: peso, color: cor, height: 1.3);

    return t.copyWith(
      headlineMedium: estilo(t.headlineMedium, 28, FontWeight.w700, EixoLabCores.azul),
      headlineSmall: estilo(t.headlineSmall, 24, FontWeight.w700, EixoLabCores.azul),
      titleLarge: estilo(t.titleLarge, 20, FontWeight.w600, EixoLabCores.azul),
      titleMedium: estilo(t.titleMedium, 17, FontWeight.w600, EixoLabCores.azul),
      titleSmall: estilo(t.titleSmall, 16, FontWeight.w600, EixoLabCores.texto),
      bodyLarge: estilo(t.bodyLarge, 16, FontWeight.w400, EixoLabCores.texto),
      bodyMedium: estilo(t.bodyMedium, 15, FontWeight.w400, EixoLabCores.texto),
      bodySmall: estilo(t.bodySmall, 13, FontWeight.w400, EixoLabCores.textoSecundario),
      labelLarge: estilo(t.labelLarge, 14, FontWeight.w600, EixoLabCores.texto),
      labelSmall: estilo(t.labelSmall, 12, FontWeight.w500, EixoLabCores.textoSecundario),
    );
  }
}
