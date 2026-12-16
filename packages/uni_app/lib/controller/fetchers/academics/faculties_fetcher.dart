import 'dart:io';

import 'package:html/parser.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:uni/http/client/cookie.dart';
import 'package:uni/utils/constants.dart';

Future<List<String>> getStudentFaculties(
  List<Cookie> cookies,
  String username,
  http.Client httpClient,
) async {
  final client = CookieClient(httpClient, cookies: () => cookies);

  final studentNumber = username.replaceFirst(
    RegExp('^up', caseSensitive: false),
    '',
  );

  final response = await client.get(
    Uri.parse(
      'https://sigarra.up.pt/up/pt/vld_entidades_geral.entidade_pagina',
    ).replace(queryParameters: {'pct_codigo': studentNumber}),
  );

  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw http.ClientException(
      'Faculty lookup failed with status ${response.statusCode}',
      response.request?.url,
    );
  }

  final document = parse(response.body);

  final facultiesList = document
      .querySelectorAll('#conteudoinner>ul a')
      .map((e) => e.text);

  if (facultiesList.isEmpty) {
    // The user is enrolled in a single faculty,
    // and the selection page is skipped.
    // We can extract the faculty from any anchor.
    final anchor = document.querySelector('a[href]');
    if (anchor != null) {
      final href = anchor.attributes['href'];
      if (href != null) {
        final uri = Uri.tryParse(href);
        if (uri != null && uri.pathSegments.isNotEmpty) {
          final faculty = uri.pathSegments[0].toLowerCase();
          if (faculties.contains(faculty)) {
            return [faculty];
          }
        }
      }
    }

    Logger().w('Failed to find student faculties in HTML response');
    return [];
  }

  // We extract the faculties from the list.
  // An example list is (201906166 (FEUP), 201906166 (FCUP)).
  final regex = RegExp(r'.*\(([A-Z]+)\)');
  return facultiesList
      .map((e) => regex.firstMatch(e)?.group(1)?.toLowerCase())
      .whereType<String>()
      .where((faculty) => faculties.contains(faculty))
      .toList();
}
