import 'package:flutter_modular/flutter_modular.dart';
import 'package:partidahora/src/features/base/submodules/social/add_group.dart';
import 'package:partidahora/src/features/base/submodules/social/group_details.dart';
import 'package:partidahora/src/core/stores/grupos_store.dart';
import 'package:partidahora/src/features/base/submodules/social/my_groups.dart';
import 'package:partidahora/src/core/ui/group_card.dart';

class SocialModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child(
      '/myGroups',
      child: (context) => const MyGroups(),
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
    r.child(
      '/addGroup',
      child: (context) => const AddGroupPage(),
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
    r.child(
      '/groupDetails',
      child: (context) {
        final args = r.args.data;
        GroupCardViewModel? vm;

        if (args is GroupCardViewModel) {
          vm = args;
        } else if (args is Map && args['id'] != null) {
          final gruposStore = Modular.get<GruposStore>();
          final grupo = gruposStore.findGrupo(args['id']);
          if (grupo != null) {
            vm = GroupCardViewModel(
              id: grupo.id,
              name: grupo.nome,
              sport: grupo.esporte,
              members: grupo.membros.length,
            );
          }
        }

        if (vm == null) {
          return const MyGroups();
        }
        return GroupDetailsPage(group: vm);
      },
      transition: TransitionType.fadeIn,
      duration: const Duration(milliseconds: 250),
    );
  }
}
