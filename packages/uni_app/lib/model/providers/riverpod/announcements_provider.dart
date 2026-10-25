import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/model/entities/announcement.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';

final announcementsProvider =
    AsyncNotifierProvider<AnnouncementsNotifier, List<Announcement>?>(
      AnnouncementsNotifier.new,
    );

class AnnouncementsNotifier extends CachedAsyncNotifier<List<Announcement>?> {
  @override
  Duration? get cacheDuration => const Duration(hours: 24); //ver qual a melhor duraçao

  @override
  Future<List<Announcement>?> loadFromStorage() async {
    //ver se fica a devolver null
    return null;
  }

  @override
  Future<List<Announcement>> loadFromRemote() async {
    //tirar hardcoded
    return [
      Announcement(
        title: 'Candidaturas 2026/2027',
        image: 'https://sigarra.up.pt/feup/pt/imagens/destaque/41653',
        link:
            'https://sigarra.up.pt/feup/pt/noticias_geral.ver_noticia?p_nr=186116',
      ),
      Announcement(
        title: 'De Bicla para a FEUP',
        image: 'https://sigarra.up.pt/feup/pt/imagens/destaque/44013',
        link: 'https://fe.up.pt/sustent/semana-da-sustentabilidade-2026/',
      ),
      Announcement(
        title: 'Serviço de Psicologia e Orientação',
        image: 'https://sigarra.up.pt/feup/pt/imagens/destaque/43733',
        link:
            'https://sigarra.up.pt/feup/pt/uni_geral.unidade_view?pv_unidade=892',
      ),
    ];
  }
}
