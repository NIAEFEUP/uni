import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uni/model/entities/app_locale.dart';
import 'package:uni/model/entities/news.dart';

Future<List<News>> fetchNews({AppLocale locale = AppLocale.pt}) async {
  final uri = Uri.https('noticias.up.pt', '/wp-json/wp/v2/posts', {
    'lang': locale.name,
    '_fields': 'title.rendered,excerpt.rendered,featured_image_src,link',
  });
  final response = await http.get(uri).timeout(const Duration(seconds: 6));

  if (response.statusCode != 200) {
    throw Exception(response.statusCode);
  }

  final body = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  return body
      .map((dynamic item) => News.fromJson(item as Map<String, dynamic>))
      .where((news) => news.title.isNotEmpty)
      .toList();
}
