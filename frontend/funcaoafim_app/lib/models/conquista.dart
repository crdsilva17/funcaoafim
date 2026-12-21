class Conquista {
  const Conquista({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.conquistada,
  });

  final int id;
  final String titulo;
  final String descricao;
  final bool conquistada;

  factory Conquista.fromJson(Map<String, dynamic> json) => Conquista(
        id: (json['id'] as num).toInt(),
        titulo: json['titulo'] as String,
        descricao: json['descricao'] as String,
        conquistada: json['conquistada'] as bool,
      );
}
