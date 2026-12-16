import 'package:flutter_test/flutter_test.dart';
import 'package:uni/controller/fetchers/campus/restaurant_fetcher.dart';
import 'package:uni/model/entities/meal.dart';
import 'package:uni/model/entities/restaurant.dart';
import 'package:uni/model/utils/day_of_week.dart';

Meal _meal(String name, DayOfWeek day) => Meal(
  'Prato do Dia',
  name,
  name,
  DateTime.utc(2026, 12, 14 + day.index),
  dbDayOfWeek: day.index,
);

Restaurant _restaurant(String name, List<Meal> meals) => Restaurant(
  null,
  null,
  null,
  name,
  name,
  'lunch',
  2,
  '',
  [],
  '',
  meals: meals,
);

List<String> _mealNames(Restaurant restaurant) =>
    restaurant.meals.map((meal) => meal.namePt).toList();

void main() {
  group('RestaurantFetcher.filterClosedRestaurants', () {
    final fetcher = RestaurantFetcher();

    test('keeps restaurants without closed meals untouched', () {
      final restaurants = fetcher.filterClosedRestaurants([
        _restaurant('Open', [
          _meal('Bitoque', DayOfWeek.monday),
          _meal('Francesinha', DayOfWeek.tuesday),
        ]),
      ]);

      expect(_mealNames(restaurants.single), ['Bitoque', 'Francesinha']);
    });

    test('removes only the closed days, keeping the other meals', () {
      final restaurants = fetcher.filterClosedRestaurants([
        _restaurant('Partly closed', [
          _meal('FERIADO', DayOfWeek.monday),
          _meal('Bitoque', DayOfWeek.tuesday),
        ]),
      ]);

      expect(_mealNames(restaurants.single), ['Bitoque']);
      expect(restaurants.single.getMealsOfDay(DayOfWeek.monday), isEmpty);
    });

    test('removes a restaurant whose meals are all closed', () {
      final restaurants = fetcher.filterClosedRestaurants([
        _restaurant('Closed', [
          _meal('ENCERRADO', DayOfWeek.monday),
          _meal('ENCERRADO', DayOfWeek.tuesday),
        ]),
        _restaurant('Open', [_meal('Bitoque', DayOfWeek.monday)]),
      ]);

      expect(restaurants.map((restaurant) => restaurant.namePt), ['Open']);
    });

    test('removes a restaurant without meals', () {
      final restaurants = fetcher.filterClosedRestaurants([
        _restaurant('Empty', []),
      ]);

      expect(restaurants, isEmpty);
    });

    test('recognises every closed label', () {
      for (final label in [
        'ENCERRADO',
        'FERIADO',
        'Unidade de Alimentação Encerrada Temporariamente',
      ]) {
        final restaurants = fetcher.filterClosedRestaurants([
          _restaurant('Closed', [_meal(label, DayOfWeek.monday)]),
        ]);

        expect(restaurants, isEmpty, reason: label);
      }
    });

    test('does not treat closed labels with other casing as closed', () {
      // Matching is exact: only the labels SIGARRA and UP Menus use count.
      final restaurants = fetcher.filterClosedRestaurants([
        _restaurant('Open', [_meal('Encerrado', DayOfWeek.monday)]),
      ]);

      expect(_mealNames(restaurants.single), ['Encerrado']);
    });
  });
}
