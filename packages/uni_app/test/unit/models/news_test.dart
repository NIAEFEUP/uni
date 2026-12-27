import 'package:flutter_test/flutter_test.dart';
import 'package:uni/model/entities/news.dart';

void main() {
  test('reads plain text from the current WordPress posts response', () {
    final news = News.fromJson({
      'title': {'rendered': 'Science &amp; Innovation'},
      'excerpt': {'rendered': '<p>Research at <strong>U.Porto</strong>.</p>\n'},
      'featured_image_src': 'https://noticias.up.pt/image.jpg',
      'link': 'https://noticias.up.pt/en/article/',
    });

    expect(news.title, 'Science & Innovation');
    expect(news.description, 'Research at U.Porto.');
    expect(news.image, 'https://noticias.up.pt/image.jpg');
    expect(news.link, 'https://noticias.up.pt/en/article/');
  });
}
