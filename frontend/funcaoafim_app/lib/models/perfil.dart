class Perfil {
  const Perfil({
    required this.nome,
    required this.email,
    required this.pontos,
    required this.nivel,
    required this.pontosParaProximoNivel,
    required this.questoesAcertadas,
    required this.totalQuestoes,
  });

  final String nome;
  final String email;
  final int pontos;
  final int nivel;
  final int pontosParaProximoNivel;
  final int questoesAcertadas;
  final int totalQuestoes;

  factory Perfil.fromJson(Map<String, dynamic> json) => Perfil(
        nome: json['nome'] as String,
        email: json['email'] as String,
        pontos: (json['pontos'] as num).toInt(),
        nivel: (json['nivel'] as num).toInt(),
        pontosParaProximoNivel: (json['pontosParaProximoNivel'] as num).toInt(),
        questoesAcertadas: (json['questoesAcertadas'] as num).toInt(),
        totalQuestoes: (json['totalQuestoes'] as num).toInt(),
      );
}
