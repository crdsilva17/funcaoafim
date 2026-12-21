import 'conquista.dart';

/// Resultado de `POST /api/questoes/{id}/responder`.
class RespostaResultado {
  const RespostaResultado({
    required this.correta,
    required this.feedback,
    required this.explicacao,
    required this.pontosGanhos,
    required this.pontosTotais,
    required this.nivel,
    required this.subiuDeNivel,
    required this.percentualModulo,
    required this.moduloConcluido,
    required this.novasConquistas,
  });

  final bool correta;
  final String feedback;

  /// Só vem preenchida quando a resposta está correta.
  final String? explicacao;
  final int pontosGanhos;
  final int pontosTotais;
  final int nivel;
  final bool subiuDeNivel;
  final int percentualModulo;
  final bool moduloConcluido;
  final List<Conquista> novasConquistas;

  factory RespostaResultado.fromJson(Map<String, dynamic> json) => RespostaResultado(
        correta: json['correta'] as bool,
        feedback: json['feedback'] as String,
        explicacao: json['explicacao'] as String?,
        pontosGanhos: (json['pontosGanhos'] as num).toInt(),
        pontosTotais: (json['pontosTotais'] as num).toInt(),
        nivel: (json['nivel'] as num).toInt(),
        subiuDeNivel: json['subiuDeNivel'] as bool,
        percentualModulo: (json['percentualModulo'] as num).toInt(),
        moduloConcluido: json['moduloConcluido'] as bool,
        novasConquistas: (json['novasConquistas'] as List<dynamic>? ?? const [])
            .map((e) => Conquista.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
