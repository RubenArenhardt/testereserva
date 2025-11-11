import 'package:cloud_firestore/cloud_firestore.dart';

class GamesModel {
  final String? id;
  final String host;
  final String estabelecimentoId;
  final String esporte;
  final String cidade;
  final DateTime dthrIni;
  final DateTime dthrFim;
  final String status;
  final bool isInvitesOnly;
  final Map<String, dynamic> regras;
  final Map<String, String> participantes;

  GamesModel({
    this.id,
    required this.host,
    required this.estabelecimentoId,
    required this.esporte,
    required this.cidade,
    required this.dthrIni,
    required this.dthrFim,
    required this.status,
    required this.isInvitesOnly,
    required this.regras,
    required this.participantes,
  });

  GamesModel copyWith({
    String? id,
    String? host,
    String? estabelecimentoId,
    String? esporte,
    String? cidade,
    DateTime? dthrIni,
    DateTime? dthrFim,
    String? status,
    bool? isInvitesOnly,
    Map<String, dynamic>? regras,
    Map<String, String>? participantes,
  }) {
    return GamesModel(
      id: id ?? this.id,
      host: host ?? this.host,
      estabelecimentoId: estabelecimentoId ?? this.estabelecimentoId,
      esporte: esporte ?? this.esporte,
      cidade: cidade ?? this.cidade,
      dthrIni: dthrIni ?? this.dthrIni,
      dthrFim: dthrFim ?? this.dthrFim,
      status: status ?? this.status,
      isInvitesOnly: isInvitesOnly ?? this.isInvitesOnly,
      regras: regras ?? this.regras,
      participantes: participantes ?? this.participantes,
    );
  }

  factory GamesModel.fromMap(Map<String, dynamic> map, {required String id}) {
    return GamesModel(
      id: id,
      host: map['hostId'],
      estabelecimentoId: map['estabelecimentoId'],
      esporte: map['esporte'],
      cidade: map['cidade'],
      dthrIni: (map['dataHoraInicio'] as Timestamp).toDate(),
      dthrFim: (map['dataHoraFim'] as Timestamp).toDate(),
      status: map['status'],
      isInvitesOnly: map['isInvitesOnly'],
      regras: Map<String, dynamic>.from(map['regras']),
      participantes: Map<String, String>.from(map['participantes']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hostId': host,
      'estabelecimentoId': estabelecimentoId,
      'esporte': esporte,
      'cidade': cidade,
      'dataHoraInicio': Timestamp.fromDate(dthrIni),
      'dataHoraFim': Timestamp.fromDate(dthrFim),
      'status': status,
      'isInvitesOnly': isInvitesOnly,
      'regras': regras,
      'participantes': participantes,
    };
  }
}
