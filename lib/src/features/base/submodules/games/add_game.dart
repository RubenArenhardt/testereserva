import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/estabelecimento.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/stores/estabelecimentos_store.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';

class AddGameScreen extends StatefulWidget {
  const AddGameScreen({super.key});

  @override
  State<StatefulWidget> createState() => _AddGameScreenState();
}

class _AddGameScreenState extends State<AddGameScreen> {
  final gamesStore = Modular.get<GamesStore>();
  final user = Modular.get<UserStore>();

  String esporte = '';
  DateTime data = DateTime.now();
  String idLocal = '';
  final _localController = TextEditingController();
  String horario = '';
  int idadeMin = 0, idadeMax = 0;
  String sexo = 'misto';
  int vagas = 0;
  bool invitesOnly = false;
  String cidade = '';

  final List<String> esportes = const [
    'Futsal',
    'Futebol',
    'Vôlei',
    'Basquete',
    'Tênis',
    'Handebol',
    'Corrida',
    'Natação',
    'Ciclismo',
    'Crossfit',
  ];

  List<String> horariosDisponiveis = [];
  List<EstabelecimentoModel> estabelecimentos =
      Modular.get<EstabelecimentoStore>().estabelecimentos;

  late var firstDate = DateTime.now();
  late var lastDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    firstDate = DateTime.now();
    lastDate = firstDate.add(Duration(days: 365));
  }

  void _gerarHorariosDisponiveis() {
    if (idLocal.isEmpty) return;

    List<String> horarios = [];
    final estabelecimento = estabelecimentos.firstWhere(
      (est) => est.id == idLocal,
    );
    final reservas = estabelecimento.reservas ?? {};

    for (int i = 8; i <= 22; i++) {
      if (i == 12) continue;

      final horarioInicio = DateTime(data.year, data.month, data.day, i);
      final horarioFim = horarioInicio.add(const Duration(hours: 1));

      bool isReservado = reservas.entries.any((reserva) {
        final timestamp = DateTime.parse(reserva.key);
        return timestamp.isAtSameMomentAs(horarioInicio);
      });

      if (!isReservado) {
        horarios.add(
          '${horarioInicio.hour.toString().padLeft(2, '0')}:${horarioInicio.minute.toString().padLeft(2, '0')} - ${horarioFim.hour.toString().padLeft(2, '0')}:${horarioFim.minute.toString().padLeft(2, '0')}',
        );
      }
    }
    setState(() {
      horariosDisponiveis = horarios;
    });
  }

  bool validaCampos() {
    bool isEstadoPadrao =
        esporte == '' &&
        idLocal == '' &&
        horario == '' &&
        idadeMin == 0 &&
        idadeMax == 0 &&
        vagas == 0;

    return !isEstadoPadrao;
  }

  showEstabelecimentosDialog() async {
    showDialog(
      context: context,

      builder: (BuildContext context) {
        return Dialog(
          child: SelectLocal(
            estabelecimentos:
                Modular.get<EstabelecimentoStore>().estabelecimentos,
            esporte: esporte,
            onChanged: (EstabelecimentoModel est) {
              setState(() {
                idLocal = est.id;
                cidade = est.cidade;
                horario = '';
                _localController.text = est.nome;
              });

              _gerarHorariosDisponiveis();
            },
          ),
        );
      },
    );
  }

  criaJogo() {
    final parts = horario.split(' - ');
    final horaIniParts = parts[0].split(':');
    final horaFimParts = parts[1].split(':');

    final dthrIni = DateTime(
      data.year,
      data.month,
      data.day,
      int.parse(horaIniParts[0]),
      int.parse(horaIniParts[1]),
    );

    final dthrFim = DateTime(
      data.year,
      data.month,
      data.day,
      int.parse(horaFimParts[0]),
      int.parse(horaFimParts[1]),
    );

    gamesStore.addGame(
      GamesModel(
        host: user.userFirebase!.uid,
        estabelecimentoId: idLocal,
        esporte: esporte,
        cidade: cidade,
        dthrIni: dthrIni,
        dthrFim: dthrFim,
        status: 'ativo',
        isInvitesOnly: invitesOnly,
        regras: {
          'faixaEtariaMaxima': idadeMax,
          'faixaEtariaMinima': idadeMin,
          'SeparacaoPorGenero': sexo,
        },
        participantes: {user.userFirebase!.uid: 'confirmado'},
      ),
    ).then((_) {
      _gerarHorariosDisponiveis();
      Modular.to.pushNamed('/base/games/myGames');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(15),

          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      hintText: 'SELECIONE UM ESPORTE',

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),

                        borderSide: const BorderSide(color: Color(0xFF76777E)),
                      ),

                      isDense: true,

                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,

                        horizontal: 12,
                      ),
                    ),

                    items: esportes
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,

                            child: Text(e),
                          ),
                        )
                        .toList(),

                    onChanged: (Object? value) {
                      setState(() {
                        esporte = value.toString();
                        idLocal = '';
                        _localController.clear();
                        cidade = '';
                      });
                    },
                  ),

                  Text('Data'),

                  InkWell(
                    onTap: () {
                      showDatePicker(
                        context: context,

                        firstDate: firstDate,

                        lastDate: lastDate,
                      ).then(
                        (value) => setState(() {
                          data = value!;

                          _gerarHorariosDisponiveis();
                        }),
                      );
                    },

                    child: Container(
                      width: double.infinity,

                      padding: const EdgeInsets.all(8),

                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF76777E)),

                        borderRadius: BorderRadius.circular(8.0),
                      ),

                      child: Text(
                        '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}',
                      ),
                    ),
                  ),

                  Text('Local'),

                  TextFormField(
                    controller: _localController,

                    readOnly: true,

                    decoration: InputDecoration(
                      hintText: 'SELECIONE UM ESTABELECIMENTO',

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),

                        borderSide: const BorderSide(color: Color(0xFF76777E)),
                      ),

                      suffixIcon: InkWell(
                        onTap: esporte.isEmpty
                            ? null
                            : () {
                                showEstabelecimentosDialog();
                              },
                        child: Icon(Icons.home),
                      ),
                    ),
                  ),

                  Text('Idade'),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          keyboardType: TextInputType.number,

                          decoration: InputDecoration(
                            hintText: 'Min',

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),

                              borderSide: const BorderSide(
                                color: Color(0xFF76777E),
                              ),
                            ),
                          ),

                          onChanged: (value) =>
                              setState(() => idadeMin = int.parse(value)),
                        ),
                      ),

                      Expanded(child: SizedBox()),

                      Expanded(
                        child: TextFormField(
                          keyboardType: TextInputType.number,

                          decoration: InputDecoration(
                            hintText: 'Max',

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),

                              borderSide: const BorderSide(
                                color: Color(0xFF76777E),
                              ),
                            ),
                          ),

                          onChanged: (value) =>
                              setState(() => idadeMax = int.parse(value)),
                        ),
                      ),
                    ],
                  ),

                  Text('Horario'),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      hintText: 'Nenhum horário selecionado',

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),

                        borderSide: const BorderSide(color: Color(0xFF76777E)),
                      ),

                      isDense: true,

                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,

                        horizontal: 12,
                      ),
                    ),

                    initialValue: horariosDisponiveis.contains(horario)
                        ? horario
                        : null,

                    items: horariosDisponiveis
                        .map(
                          (e) => DropdownMenuItem<String>(
                            value: e,

                            child: Text(e),
                          ),
                        )
                        .toList(),

                    onChanged: idLocal != ''
                        ? (Object? value) {
                            setState(() => horario = value.toString());
                          }
                        : null,
                  ),

                  Text('Sexo'),

                  Row(
                    children: [
                      Expanded(
                        child: IconButton(
                          style: sexo == 'masculino'
                              ? IconButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,

                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
                              : null,

                          onPressed: () {
                            setState(() {
                              sexo = 'masculino';
                            });
                          },

                          icon: Icon(Icons.male),
                        ),
                      ),

                      Expanded(
                        child: IconButton(
                          style: sexo == 'misto'
                              ? IconButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,

                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
                              : null,

                          onPressed: () {
                            setState(() {
                              sexo = 'misto';
                            });
                          },

                          icon: Icon(Icons.balance),
                        ),
                      ),

                      Expanded(
                        child: IconButton(
                          style: sexo == 'feminino'
                              ? IconButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primary,

                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                )
                              : null,

                          onPressed: () {
                            setState(() {
                              sexo = 'feminino';
                            });
                          },

                          icon: Icon(Icons.female),
                        ),
                      ),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Expanded(child: Text('N° de jogadores')),

                      Expanded(
                        child: TextFormField(
                          keyboardType: TextInputType.number,

                          decoration: InputDecoration(
                            hintText: 'Vagas',

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),

                              borderSide: const BorderSide(
                                color: Color(0xFF76777E),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Expanded(child: Text('Apenas Convites?')),

                      Expanded(
                        child: Checkbox(
                          value: invitesOnly,

                          onChanged: (value) =>
                              setState(() => invitesOnly = value!),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,

                    children: [
                      TextButton(
                        onPressed: () {
                          validaCampos()
                              ? criaJogo()
                              : ScaffoldMessenger(
                                  child: SnackBar(
                                    content: Text('Há valores faltando'),
                                  ),
                                );
                        },
                        child: Text("Confirmar"),
                      ),
                      SizedBox(width: 15),
                      TextButton(
                        onPressed: () {
                          Modular.to.pushNamed('/base/games/myGames');
                        },
                        child: Text("Cancelar"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SelectLocal extends StatefulWidget {
  final ValueChanged<EstabelecimentoModel>? onChanged;

  final List<EstabelecimentoModel> estabelecimentos;
  final String esporte;

  const SelectLocal({
    super.key,
    this.onChanged,
    required this.estabelecimentos,
    required this.esporte,
  });

  @override
  State<SelectLocal> createState() => _SelectLocalState();
}

class _SelectLocalState extends State<SelectLocal> {
  List<EstabelecimentoModel> filteredEstabelecimentos = [];

  @override
  void initState() {
    super.initState();
    if (widget.esporte.isNotEmpty) {
      filteredEstabelecimentos = widget.estabelecimentos.where((est) {
        return est.quadras.values.any(
          (quadra) => quadra['esporte'] == widget.esporte,
        );
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: filteredEstabelecimentos.isEmpty
          ? const Center(
              child: Text(
                'Não há estabelecimentos disponíveis para este esporte.',
                textAlign: TextAlign.center,
              ),
            )
          : GridView.count(
              padding: const EdgeInsets.all(12),
              crossAxisCount: 3,
              shrinkWrap: true,
              primary: false,
              physics: const ClampingScrollPhysics(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: List.generate(filteredEstabelecimentos.length, (index) {
                final est = filteredEstabelecimentos[index];
                return InkWell(
                  onTap: () {
                    if (widget.onChanged != null) {
                      widget.onChanged!(est);
                    }
                    Navigator.pop(context);
                  },
                  child: Card(
                    color: Colors.orange,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(est.nome),
                        Text(est.endereco),
                        Text(est.cidade),
                        Text(est.preco.toString()),
                      ],
                    ),
                  ),
                );
              }),
            ),
    );
  }
}
