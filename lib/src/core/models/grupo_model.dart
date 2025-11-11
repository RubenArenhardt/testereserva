class GrupoModel {
  final String? id;
  final String nome;
  final String esporte;
  final List<String> membros;
  final bool isPrivate;
  final String criadorId;

  GrupoModel({
    this.id,
    required this.nome,
    required this.esporte,
    required this.membros,
    required this.isPrivate,
    required this.criadorId,
  });

  factory GrupoModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return GrupoModel(
      id: id,
      nome: map['nome'] ?? '',
      esporte: map['esporte'] ?? '',
      membros: List<String>.from(map['membros'] ?? []),
      isPrivate: map['isPrivate'] ?? false,
      criadorId: map['criadorId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'esporte': esporte,
      'membros': membros,
      'isPrivate': isPrivate,
      'criadorId': criadorId,
    };
  }

  GrupoModel copyWith({
    String? id,
    String? nome,
    String? esporte,
    List<String>? membros,
    bool? isPrivate,
    String? criadorId,
  }) {
    return GrupoModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      esporte: esporte ?? this.esporte,
      membros: membros ?? this.membros,
      isPrivate: isPrivate ?? this.isPrivate,
      criadorId: criadorId ?? this.criadorId,
    );
  }
}
