import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/fetchers/campus/announcement_fetcher.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/model/entities/announcement.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';

final announcementsProvider =
    AsyncNotifierProvider<AnnouncementsNotifier, List<Announcement>?>(
      AnnouncementsNotifier.new,
    );

class AnnouncementsNotifier extends CachedAsyncNotifier<List<Announcement>?> {
  @override
  Duration? get cacheDuration => const Duration(hours: 24);

  @override
  Future<List<Announcement>?> loadFromStorage() async {
    return Database().announcements;
  }

  @override
  Future<List<Announcement>> loadFromRemote() async {
    final session = await ref.read(sessionProvider.future);

    if (session == null) {
      return [];
    }

    final announcements = await fetchAnnouncements(session.faculties);

    await Database().saveAnnouncements(announcements);

    return announcements;
  }
}
