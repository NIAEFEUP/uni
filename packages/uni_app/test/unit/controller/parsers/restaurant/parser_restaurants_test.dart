import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:uni/controller/parsers/restaurant/parser_restaurants.dart';
import 'package:uni/model/entities/restaurant.dart';
import 'package:uni/model/utils/day_of_week.dart';
import 'package:uni/utils/constants.dart';

/// Builds a response the way SIGARRA sends it: ISO-8859-15 bytes, which the
/// http package decodes as latin1.
Response _sigarraResponse(String html) => Response.bytes(
  latin1.encode(html),
  200,
  headers: {'content-type': 'text/html; charset=iso-8859-15'},
);

/// Wraps [content] in the page structure the parser expects.
String _page(String content) =>
    '<html><body><div id="conteudoinner">$content</div></body></html>';

Restaurant _byName(List<Restaurant> restaurants, String name) =>
    restaurants.singleWhere((restaurant) => restaurant.namePt == name);

void main() {
  group('getRestaurantsFromHtml', () {
    group('FEUP menu page', () {
      late List<Restaurant> restaurants;

      setUpAll(() {
        final html = File(
          'test/unit/resources/restaurants_example.html',
        ).readAsStringSync();
        restaurants = getRestaurantsFromHtml(_sigarraResponse(html));
      });

      test('finds every restaurant listed in the index, in order', () {
        expect(restaurants.map((restaurant) => restaurant.namePt), [
          'Grill',
          'Cafetaria - Restaurante FEUP',
          'Restaurante do INEGI',
          'Cantina - Almoço',
          'Cantina - Jantar',
          'Ementa Bar INESC TEC',
        ]);
      });

      test('puts each value in the right Restaurant field', () {
        final inegi = _byName(restaurants, 'Restaurante do INEGI');

        expect(inegi.id, isNull);
        expect(inegi.typePt, isNull);
        expect(inegi.typeEn, isNull);
        expect(inegi.nameEn, 'Restaurante do INEGI');
        expect(inegi.period, '');
        expect(inegi.campusId, Faculty.feup.campus.id);
        expect(inegi.reference, '5');
        expect(inegi.openingHours, isEmpty);
        expect(inegi.email, '');
      });

      test('reads the anchor id of each restaurant as its reference', () {
        expect(restaurants.map((restaurant) => restaurant.reference), [
          '2',
          '4',
          '5',
          '6',
          '7',
          '8',
        ]);
      });

      test('gives no meals to restaurants with an empty menu table', () {
        for (final name in ['Grill', 'Cantina - Almoço', 'Cantina - Jantar']) {
          expect(_byName(restaurants, name).meals, isEmpty, reason: name);
        }
      });

      test('reads one meal per dish column and day', () {
        expect(
          _byName(restaurants, 'Cafetaria - Restaurante FEUP').meals,
          hasLength(12),
        );
        expect(
          _byName(restaurants, 'Restaurante do INEGI').meals,
          hasLength(6),
        );
        expect(
          _byName(restaurants, 'Ementa Bar INESC TEC').meals,
          hasLength(9),
        );
      });

      test('reads the type, name, date and weekday of a meal', () {
        final meal = _byName(restaurants, 'Restaurante do INEGI').meals.first;

        expect(meal.type, 'Prato de Carne');
        expect(meal.namePt, 'Feijoada à transmontana');
        expect(meal.nameEn, 'Feijoada à transmontana');
        expect(meal.date, DateTime.utc(2026, 12, 16));
        expect(meal.dayOfWeek, DayOfWeek.wednesday);
      });

      test('reads weekdays padded with extra spaces', () {
        // SIGARRA writes "Sexta-Feira  " with two trailing spaces.
        final fridayMeals = _byName(
          restaurants,
          'Ementa Bar INESC TEC',
        ).getMealsOfDay(DayOfWeek.friday);

        expect(fridayMeals.map((meal) => meal.namePt), [
          'Rissóis de camarão',
          'Bolonhesa au gratin',
          'Bolonhesa au gratin vegetariana',
        ]);
      });
    });

    group('edge cases', () {
      test('returns no restaurants for a page without an index', () {
        expect(getRestaurantsFromHtml(_sigarraResponse(_page(''))), isEmpty);
      });

      test('does not crash when an anchor is the last element', () {
        final html = _page(
          '<ul><li><a href="#1">Bar</a></ul>'
          '<a name="1"></a><h2>Bar</h2>',
        );

        final restaurants = getRestaurantsFromHtml(_sigarraResponse(html));

        expect(restaurants.single.namePt, 'Bar');
        expect(restaurants.single.meals, isEmpty);
      });

      test('gives no meals to a restaurant whose anchor is missing', () {
        final html = _page('<ul><li><a href="#1">Bar</a></ul>');

        final restaurants = getRestaurantsFromHtml(_sigarraResponse(html));

        expect(restaurants.single.meals, isEmpty);
      });

      test('reads weekdays with accented letters', () {
        final html = _page(
          '<ul><li><a href="#1">Bar</a></ul>'
          '<a name="1"></a><h2>Bar</h2>'
          '<table class="dados">'
          '<tr><th id="Data" colspan="2">Data</th><th id="Sopa">Sopa</th></tr>'
          '<tr>'
          '<td headers="Data">Terça-Feira </td>'
          '<td headers="Data">15-12-2026</td>'
          '<td headers="Sopa">Caldo verde</td>'
          '</tr>'
          '</table>',
        );

        final meal = getRestaurantsFromHtml(
          _sigarraResponse(html),
        ).single.meals.single;

        expect(meal.dayOfWeek, DayOfWeek.tuesday);
        expect(meal.type, 'Sopa');
        expect(meal.namePt, 'Caldo verde');
      });

      test('stops at the next restaurant when one has no menu table', () {
        final html = _page(
          '<ul><li><a href="#1">Bar</a><li><a href="#2">Grill</a></ul>'
          '<a name="1"></a><h2>Bar</h2>'
          '<a name="2"></a><h2>Grill</h2>'
          '<table class="dados">'
          '<tr><th id="Data" colspan="2">Data</th><th id="Carne">Carne</th></tr>'
          '<tr>'
          '<td headers="Data">Quarta-Feira</td>'
          '<td headers="Data">16-12-2026</td>'
          '<td headers="Carne">Bitoque</td>'
          '</tr>'
          '</table>',
        );

        final restaurants = getRestaurantsFromHtml(_sigarraResponse(html));

        expect(_byName(restaurants, 'Bar').meals, isEmpty);
        expect(_byName(restaurants, 'Grill').meals.single.namePt, 'Bitoque');
      });
    });
  });
}
