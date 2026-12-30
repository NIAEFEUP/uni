import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:uni/model/entities/faculty_service.dart';

const _defaultNiddleApiUrl = 'https://niddle-staging.niaefeup.pt/api';

const _pageSize = 100;

class NiddleServicesFetcher {
  NiddleServicesFetcher({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? _configuredBaseUrl();

  final http.Client _client;
  final String _baseUrl;

  static String _configuredBaseUrl() {
    final url = dotenv.isInitialized ? dotenv.env['NIDDLE_API_URL'] : null;
    return (url == null || url.isEmpty) ? _defaultNiddleApiUrl : url;
  }

  Future<List<FacultyService>> getServices({
    required String facultyAcronym,
    String? courseId,
  }) async {
    final facultyId = await getFacultyId(facultyAcronym);
    if (facultyId == null) {
      return [];
    }

    final services = await _getAllPages('/services', {
      'facultyId': facultyId,
      'courseId': ?courseId,
      'sortBy': 'name',
    });

    return services
        .map((item) => FacultyService.fromJson(item as Map<String, dynamic>))
        .where((service) => service.name.isNotEmpty)
        .toList();
  }

  Future<String?> getFacultyId(String acronym) async {
    final faculties = await _getAllPages('/faculties', {});
    for (final item in faculties) {
      final faculty = item as Map<String, dynamic>;
      final facultyAcronym = faculty['acronym'] as String? ?? '';
      if (facultyAcronym.toLowerCase() == acronym.toLowerCase()) {
        return faculty['id'] as String?;
      }
    }
    return null;
  }

  Future<List<dynamic>> _getAllPages(
    String path,
    Map<String, String> query,
  ) async {
    final items = <dynamic>[];
    var page = 1;
    var hasNextPage = true;

    while (hasNextPage) {
      final uri = _uri(path, {
        ...query,
        'page': '$page',
        'limit': '$_pageSize',
      });
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(
          'NIddle request to $path failed with status ${response.statusCode}',
        );
      }

      final body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      items.addAll(body['data'] as List<dynamic>? ?? const []);

      final meta = body['meta'] as Map<String, dynamic>?;
      hasNextPage = meta?['hasNextPage'] == true;
      page++;
    }

    return items;
  }

  Uri _uri(String path, Map<String, String> query) {
    final base = Uri.parse(_baseUrl);
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(path: '$basePath$path', queryParameters: query);
  }
}
