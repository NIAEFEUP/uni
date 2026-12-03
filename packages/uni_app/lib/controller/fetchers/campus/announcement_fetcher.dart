import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:uni/model/entities/announcement.dart';
import 'package:uni/sigarra/options.dart';

Future<List<Announcement>> _fetchFacultyAnnouncements(String faculty) async {
  final options = FacultyRequestOptions(faculty: faculty);
  final url = options.baseUrl.resolve('web_page.inicial');
  final response = await http.get(url).timeout(const Duration(seconds: 6));

  if (response.statusCode != 200) {
    throw Exception(response.statusCode);
  }

  final document = html_parser.parse(response.body);

  final banners = document.querySelectorAll('img.portlet-banner-new');

  final announcements = <Announcement>[];

  for (final image in banners) {
    final src = image.attributes['src']?.trim();
    final alt = image.attributes['alt']?.trim();

    final href = image.parent?.attributes['href']?.trim();

    if (src == null || href == null || src.isEmpty || href.isEmpty) {
      continue;
    }
    final title = html_parser.parseFragment(alt ?? '').text ?? '';

    final imageUrl = options.baseUrl.resolve(src).toString();
    final linkUrl = options.baseUrl.resolve(href).toString();

    final announcement = Announcement(
      title: title,
      image: imageUrl,
      link: linkUrl,
    );
    announcements.add(announcement);
  }
  return announcements;
}

Future<List<Announcement>> fetchAnnouncements(List<String> faculties) async {
  final announcements = <Announcement>[];
  var failures = 0;

  for (final faculty in faculties) {
    try {
      announcements.addAll(await _fetchFacultyAnnouncements(faculty));
    } catch (err) {
      // If it fails to fetch for a faculty, it skips so that the others show up
      Logger().w('Failed to fetch announcements for $faculty', error: err);
      failures++;
    }
  }

  if (faculties.isNotEmpty && faculties.length == failures) {
    throw Exception('Failed to fetch announcements for all faculties');
  }
  return announcements;
}
