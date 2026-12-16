import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/fetchers/campus/news_fetcher.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/model/entities/app_locale.dart';
import 'package:uni/model/entities/news.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/view/locale_notifier.dart';

final newsProvider = AsyncNotifierProvider<NewsNotifier, List<News>?>(
  NewsNotifier.new,
);

class NewsNotifier extends CachedAsyncNotifier<List<News>?> {
  @override
  Duration? get cacheDuration => const Duration(hours: 24);

  @override
  Future<List<News>?> build() {
    ref.watch(localeProvider);
    return super.build();
  }

  @override
  Future<List<News>> loadFromStorage() async {
    final english = ref.read(localeProvider) == AppLocale.en;
    // English articles have an /en/ prefix in their canonical links.
    return Database().news.where((news) {
      final path = Uri.tryParse(news.link)?.path ?? '';
      return news.title.isNotEmpty &&
          path.isNotEmpty &&
          path.startsWith('/en/') == english;
    }).toList();
  }

  @override
  Future<List<News>> loadFromRemote() async {
    final requestRef = ref;
    final locale = requestRef.read(localeProvider);
    final news = await fetchNews(locale: locale);
    if (requestRef.mounted && requestRef.read(localeProvider) == locale) {
      await Database().saveNews(news);
    }
    return news;
  }
}
