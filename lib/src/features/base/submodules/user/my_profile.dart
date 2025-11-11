import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/core/models/games_model.dart';
import 'package:partidahora/src/core/models/user_model.dart';
import 'package:intl/intl.dart';
import 'package:partidahora/src/core/models/grupo_model.dart';
import 'package:partidahora/src/core/stores/estabelecimentos_store.dart';
import 'package:partidahora/src/core/stores/games_store.dart';
import 'package:partidahora/src/core/stores/user_store.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/core/ui/group_card.dart';
import 'package:partidahora/src/core/ui/game_card.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final userStore = Modular.get<UserStore>();
  final gamesStore = Modular.get<GamesStore>();
  final gruposStore = Modular.get<GruposStore>();
  final estStore = Modular.get<EstabelecimentoStore>();
  List<GamesModel> invites = [];
  List<GrupoModel> groupInvites = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    userStore.addListener(_loadInvites);
  }

  Future<void> _loadData() async {
    await gruposStore.fetchGrupos();
    if (mounted) _loadInvites();
  }

  @override
  void dispose() {
    userStore.removeListener(_loadInvites);
    super.dispose();
  }

  void _loadInvites() {
    final user = userStore.user;
    if (user != null) {
      final userInvites = gamesStore.games
          .where((game) => user.invites.containsKey(game.id))
          .toList();

      final userGroupInvites = gruposStore.grupos
          .where((grupo) => user.groupInvites.containsKey(grupo.id))
          .toList();
      setState(() {
        invites = userInvites;
        groupInvites = userGroupInvites;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final UserModel user = userStore.user!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil de Usuário'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.person, size: 50),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.email,
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildProfileDetailCard(
                title: 'Informações Pessoais',
                details: {
                  'Gênero': user.gender,
                  'Data de Nascimento': DateFormat(
                    'dd/MM/yyyy',
                  ).format(user.birthDate),
                  'Cidade': user.city,
                },
              ),
              const SizedBox(height: 16),
              _buildProfileDetailCard(
                title: 'Esportes Praticados',
                details: {for (var sport in user.practicedSports) sport: ''},
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Convites Pendentes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      if (invites.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Text(
                              'Você não possui nenhum convite pendente.',
                            ),
                          ),
                        )
                      else
                        ...invites.map((game) {
                          return InkWell(
                            onTap: () {
                              final local = estStore.findEstabelecimento(
                                game.estabelecimentoId,
                              );

                              final vm = GameCardViewModel(
                                id: game.id!,
                                name: '${game.esporte} em ${game.cidade}',
                                location: local.nome,
                                date: game.dthrIni,
                                players: game.participantes.length,
                              );
                              Modular.to.pushNamed(
                                '/base/games/event',
                                arguments: vm,
                              );
                            },
                            child: ListTile(
                              title: Text(
                                "${game.esporte} em ${estStore.findEstabelecimento(game.estabelecimentoId).nome}",
                              ),
                              subtitle: Text(
                                DateFormat(
                                  'dd/MM/yyyy HH:mm',
                                ).format(game.dthrIni),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Convites de Grupos Pendentes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      if (groupInvites.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Text(
                              'Você não possui nenhum convite de grupo pendente.',
                            ),
                          ),
                        )
                      else
                        ...groupInvites.map((grupo) {
                          return InkWell(
                            onTap: () {
                              final vm = GroupCardViewModel(
                                id: grupo.id,
                                name: grupo.nome,
                                sport: grupo.esporte,
                                members: grupo.membros.length,
                              );
                              Modular.to.pushNamed(
                                '/base/social/groupDetails',
                                arguments: vm,
                              );
                            },
                            child: ListTile(
                              title: Text(grupo.nome),
                              subtitle: Text(grupo.esporte),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () {
                                      gruposStore.acceptGroupInvite(
                                        grupo.id!,
                                        user.id,
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      gruposStore.declineGroupInvite(
                                        grupo.id!,
                                        user.id,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileDetailCard({
    required String title,
    required Map<String, String> details,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            ...details.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (entry.value.isNotEmpty)
                      Text(
                        entry.value,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
