import 'package:html/parser.dart' show parseFragment;
import 'package:json_annotation/json_annotation.dart';
import 'package:objectbox/objectbox.dart';

@JsonSerializable()
@Entity()
class News {
  News({
    this.id = 0,
    required this.title,
    required this.description,
    required this.image,
    required this.link,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    final title = _renderedText(json, 'title');
    final description = _renderedText(json, 'excerpt');
    final image = json['featured_image_src'] as String? ?? '';
    final link = json['link'] as String? ?? '';

    return News(
      title: title,
      description: description,
      image: image,
      link: link,
    );
  }

  static String _renderedText(Map<String, dynamic> json, String field) {
    final rendered = (json[field] as Map<String, dynamic>?)?['rendered'];
    return parseFragment(rendered as String? ?? '').text?.trim() ?? '';
  }

  @Id()
  int id;

  final String title;
  final String description;
  final String image;
  final String link;
}
