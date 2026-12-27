/// Conteúdo de revisão recebido de `GET /api/revisao` e `GET /api/revisao/{id}`.
library;

enum TipoBloco {
  texto,
  formula,
  exemplo,
  dica,
  grafico;

  static TipoBloco deApi(String valor) => switch (valor) {
        'TEXTO' => TipoBloco.texto,
        'FORMULA' => TipoBloco.formula,
        'EXEMPLO' => TipoBloco.exemplo,
        'DICA' => TipoBloco.dica,
        'GRAFICO' => TipoBloco.grafico,
        _ => throw FormatException('Tipo de bloco desconhecido: $valor'),
      };
}

class BlocoRevisao {
  const BlocoRevisao({required this.tipo, this.titulo, this.texto, this.a, this.b});

  final TipoBloco tipo;

  /// Enunciado do exemplo (só em [TipoBloco.exemplo]).
  final String? titulo;
  final String? texto;

  /// Coeficientes do gráfico ilustrativo (só em [TipoBloco.grafico]).
  final double? a;
  final double? b;

  factory BlocoRevisao.fromJson(Map<String, dynamic> json) => BlocoRevisao(
        tipo: TipoBloco.deApi(json['tipo'] as String),
        titulo: json['titulo'] as String?,
        texto: json['texto'] as String?,
        a: (json['a'] as num?)?.toDouble(),
        b: (json['b'] as num?)?.toDouble(),
      );
}

class SecaoRevisao {
  const SecaoRevisao({required this.id, required this.titulo, required this.blocos});

  /// Código da seção (é o mesmo que `secaoRevisao` nas questões).
  final String id;
  final String titulo;
  final List<BlocoRevisao> blocos;

  factory SecaoRevisao.fromJson(Map<String, dynamic> json) => SecaoRevisao(
        id: json['codigo'] as String,
        titulo: json['titulo'] as String,
        blocos: (json['blocos'] as List<dynamic>? ?? const [])
            .map((e) => BlocoRevisao.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ConteudoRevisao {
  const ConteudoRevisao({
    required this.moduloId,
    required this.titulo,
    required this.resumo,
    required this.secoes,
  });

  /// 0 = visão geral; 1 em diante = módulos da trilha.
  final int moduloId;
  final String titulo;
  final String resumo;
  final List<SecaoRevisao> secoes;

  factory ConteudoRevisao.fromJson(Map<String, dynamic> json) => ConteudoRevisao(
        moduloId: (json['moduloId'] as num).toInt(),
        titulo: json['titulo'] as String,
        resumo: json['resumo'] as String,
        secoes: (json['secoes'] as List<dynamic>? ?? const [])
            .map((e) => SecaoRevisao.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// Título e resumo de um tópico, para o índice da revisão.
class ResumoRevisao {
  const ResumoRevisao({required this.id, required this.titulo, required this.resumo});

  final int id;
  final String titulo;
  final String resumo;

  factory ResumoRevisao.fromJson(Map<String, dynamic> json) => ResumoRevisao(
        id: (json['id'] as num).toInt(),
        titulo: json['titulo'] as String,
        resumo: json['resumo'] as String,
      );
}

class IndiceRevisao {
  const IndiceRevisao({required this.visaoGeral, required this.modulos});

  final ResumoRevisao visaoGeral;
  final List<ResumoRevisao> modulos;

  factory IndiceRevisao.fromJson(Map<String, dynamic> json) => IndiceRevisao(
        visaoGeral: ResumoRevisao.fromJson(json['visaoGeral'] as Map<String, dynamic>),
        modulos: (json['modulos'] as List<dynamic>)
            .map((e) => ResumoRevisao.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
