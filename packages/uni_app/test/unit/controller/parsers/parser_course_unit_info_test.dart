import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:uni/controller/parsers/parser_course_unit_info.dart';
import 'package:uni/utils/constants.dart';

/// The page SIGARRA returns when another faculty owns the course unit.
http.Response _redirectTo(String faculty) => http.Response(
  '<html><head><meta http-equiv="Refresh" content="0;'
  'url=http://sigarra.up.pt/$faculty/ucurr_geral.ficha_uc_view'
  '?pv_ocorrencia_id=588360"></head></html>',
  200,
);

void main() {
  group('parseOwnerFaculty', () {
    test('returns the faculty of the redirect', () {
      expect(parseOwnerFaculty(_redirectTo('feup')), Faculty.feup);
    });

    test('returns null for a normal page, even if it links to a faculty', () {
      final response = http.Response(
        '<a href="https://sigarra.up.pt/fcup/pt/web_page.inicial">FCUP</a>',
        200,
      );

      expect(parseOwnerFaculty(response), isNull);
    });

    test('returns null for an unknown faculty', () {
      expect(parseOwnerFaculty(_redirectTo('abc')), isNull);
    });
  });
}
