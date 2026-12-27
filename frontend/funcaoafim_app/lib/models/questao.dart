enum TipoQuestao {
  multiplaEscolha,
  numerica,
  reta;

  /// Converte o valor enviado pela API ("MULTIPLA_ESCOLHA", "NUMERICA", "RETA").
  static TipoQuestao deApi(String valor) => switch (valor) {
        'MULTIPLA_ESCOLHA' => TipoQuestao.multiplaEscolha,
        'NUMERICA' => TipoQuestao.numerica,
        'RETA' => TipoQuestao.reta,
        _ => throw FormatException('Tipo de questão desconhecido: $valor'),
      };
}

class Questao {
  const Questao({
    required this.id,
    required this.ordem,
    required this.tipo,
    required this.enunciado,
    required this.opcoes,
    required this.pontos,
    required this.acertada,
    this.secaoRevisao,
  });

  final int id;
  final int ordem;
  final TipoQuestao tipo;
  final String enunciado;

  /// Alternativas (vazia fora de múltipla escolha). A resposta enviada é o índice, começando em 0.
  final List<String> opcoes;
  final int pontos;
  final bool acertada;

  /// Código da seção de revisão relacionada à questão (pode ser nulo).
  final String? secaoRevisao;

  factory Questao.fromJson(Map<String, dynamic> json) => Questao(
        id: (json['id'] as num).toInt(),
        ordem: (json['ordem'] as num).toInt(),
        tipo: TipoQuestao.deApi(json['tipo'] as String),
        enunciado: json['enunciado'] as String,
        opcoes: (json['opcoes'] as List<dynamic>? ?? const [])
            .map((e) => e as String)
            .toList(),
        pontos: (json['pontos'] as num).toInt(),
        acertada: json['acertada'] as bool,
        secaoRevisao: json['secaoRevisao'] as String?,
      );
}
