import 'package:objectbox/objectbox.dart';

@Entity()
class Announcement {
  Announcement({
    this.id = 0,
    required this.title,
    required this.image,
    required this.link,
  });

  @Id()
  int id;

  final String title;
  final String image;
  final String link;
}
