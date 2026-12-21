class ModuloResumo {
  const ModuloResumo({
    required this.id,
    required this.ordem,
    required this.titulo,
    required this.descricao,
    required this.totalQuestoes,
    required this.questoesAcertadas,
    required this.percentual,
    required this.desbloqueado,
  });

  final int id;
  final int ordem;
  final String titulo;
  final String descricao;
  final int totalQuestoes;
  final int questoesAcertadas;

  /// 0 a 100.
  final int percentual;
  final bool desbloqueado;

  factory ModuloResumo.fromJson(Map<String, dynamic> json) => ModuloResumo(
        id: (json['id'] as num).toInt(),
        ordem: (json['ordem'] as num).toInt(),
        titulo: json['titulo'] as String,
        descricao: json['descricao'] as String,
        totalQuestoes: (json['totalQuestoes'] as num).toInt(),
        questoesAcertadas: (json['questoesAcertadas'] as num).toInt(),
        percentual: (json['percentual'] as num).toInt(),
        desbloqueado: json['desbloqueado'] as bool,
      );
}
