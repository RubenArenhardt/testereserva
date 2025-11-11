class EstabelecimentoModel {
  final String id;
  final String nome;
  final String endereco;
  final String cidade;
  final double preco;
  final String imagem;
  final Map<String, Map> quadras;
  final Map<String, dynamic>? reservas;

  EstabelecimentoModel({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.cidade,
    required this.preco,
    required this.imagem,
    required this.quadras,
    this.reservas,
  });

  factory EstabelecimentoModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    return EstabelecimentoModel(
      id: id,
      nome: map['nome'],
      endereco: map['endereco'],
      cidade: map['cidade'],
      preco: map['precoPorHorario'],
      imagem: map['imagemUrl'],
      quadras: Map<String, Map>.from(map['quadras']),
      reservas: map['reservas'] != null
          ? Map<String, dynamic>.from(map['reservas'])
          : null,
    );
  }

  EstabelecimentoModel copyWith({
    String? id,
    String? nome,
    String? endereco,
    String? cidade,
    double? preco,
    String? imagem,
    Map<String, Map>? quadras,
    Map<String, dynamic>? reservas,
  }) {
    return EstabelecimentoModel(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      endereco: endereco ?? this.endereco,
      cidade: cidade ?? this.cidade,
      preco: preco ?? this.preco,
      imagem: imagem ?? this.imagem,
      quadras: quadras ?? this.quadras,
      reservas: reservas ?? this.reservas,
    );
  }
}
