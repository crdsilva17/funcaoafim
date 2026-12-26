import 'package:material_ui/material_ui.dart';

/// Paleta oficial da EixoLab. É o único lugar com códigos de cor do app.
class EixoLabCores {
  const EixoLabCores._();

  // Paleta oficial
  static const Color azul = Color(0xFF173B67); // primária: cabeçalho, estrutura, títulos
  static const Color turquesa = Color(0xFF087E8B); // secundária: ações, progresso, seleção
  static const Color ambar = Color(0xFFF2B544); // destaque: pontos, XP, conquistas
  static const Color fundo = Color(0xFFF3F6FA);
  static const Color texto = Color(0xFF263445);
  static const Color branco = Color(0xFFFFFFFF);
  static const Color sucesso = Color(0xFF249B68);
  static const Color erro = Color(0xFFD9534F);

  // Derivadas (tons das cores oficiais, para fundos de avisos e bordas)
  static const Color textoSecundario = Color(0xFF51617A);
  static const Color borda = Color(0xFFC9D3E0);
  static const Color trilhaProgresso = Color(0xFFDDE5EF);
  static const Color turquesaClaro = Color(0xFFD9EEF0);
  static const Color azulClaro = Color(0xFFDCE5F1);
  static const Color ambarClaro = Color(0xFFFCEFD2);
  static const Color sucessoClaro = Color(0xFFDDF2E8);
  static const Color erroClaro = Color(0xFFFBE4E3);
}
