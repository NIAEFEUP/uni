import 'package:html/parser.dart';
import 'package:http/http.dart' as http;
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/controller/parsers/restaurant/parser_multirest.dart';
import 'package:uni/controller/parsers/restaurant/parser_restaurants.dart';
import 'package:uni/model/entities/meal.dart';
import 'package:uni/model/entities/restaurant.dart';
import 'package:uni/model/utils/day_of_week.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/utils/constants.dart';
import 'package:up_menus/up_menus.dart';

/// Class for fetching the menu
class RestaurantFetcher {
  // keeping it as list, if some day other faculties add useful information to their Sigarra menu page
  static final _sigarraMenuEndpoints = <String>[
    '${NetworkRouter.getBaseUrl(Faculty.feup.name)}CANTINA.EMENTASHOW', // for 'Restaurante do INEGI' and 'Ementa Bar INESC TEC' (the remaining restaurants come from UP Menus API and Multirest)
  ];

  // PT names of restaurants that come only from Sigarra endpoints
  // (multirest and sasup don't have these restaurants)
  static const _sigarraOnlyRestaurants = {
    'Restaurante do INEGI',
    'Ementa Bar INESC TEC',
  };

  Restaurant convertToRestaurant(
    Establishment establishment,
    Iterable<DayMenu> dayMenus,
    String period,
  ) {
    final meals = <Meal>[];
    for (final dayMenu in dayMenus) {
      for (final dish in dayMenu.dishes) {
        final mealsNames = meals.map((meal) => meal.namePt).toList();
        if (!mealsNames.contains(dish.dish.namePt)) {
          meals.add(
            Meal(
              dish.dishType.namePt,
              dish.dish.namePt,
              dish.dish.nameEn ?? dish.dish.namePt,
              dayMenu.day,
              dbDayOfWeek: parseDateTime(dayMenu.day).index,
            ),
          );
        }
      }
    }
    return Restaurant(
      establishment.id,
      establishment.type.namePt,
      establishment.type.nameEn,
      establishment.namePt,
      establishment.nameEn,
      period,
      establishment.campus.id,
      '',
      establishment.schedules
          .map((schedule) => '${schedule.startHour} - ${schedule.finishHour}')
          .toList(),
      establishment.contacts.first.value,
      meals: meals,
    );
  }

  Future<List<Restaurant>> fetchSASUPRestaurants() async {
    // TODO: change the implementation to accommodate changes for the new UI.
    final upMenus = UPMenusApi();
    final establishments = await upMenus.establishments.list();
    final restaurants = <Restaurant>[];

    const periods = [
      {'period': Period.lunch, 'meal': 'lunch'},
      {'period': Period.dinner, 'meal': 'dinner'},
      {'period': Period.snackBar, 'meal': 'snackbar'},
      {'period': Period.breakfast, 'meal': 'breakfast'},
    ];

    for (final establishment in establishments) {
      if (establishment.dayMenu == false) {
        continue;
      }

      for (final period in periods) {
        restaurants.add(
          convertToRestaurant(
            establishment,
            await upMenus.dayMenus.get(
              establishment.id,
              period['period']! as Period,
            ),
            period['meal']! as String,
          ),
        );
      }
    }
    return restaurants;
  }

  Future<List<Restaurant>> fetchSigarraRestaurants(Session session) async {
    final restaurants = <Restaurant>[];

    final responses = _sigarraMenuEndpoints.map(
      (url) => NetworkRouter.getWithCookies(url, {}, session),
    );

    await Future.wait(responses).then((value) {
      for (final response in value) {
        final sigarraRestaurants = getRestaurantsFromHtml(response);
        restaurants.addAll(
          sigarraRestaurants.where(
            (restaurant) => _sigarraOnlyRestaurants.contains(restaurant.namePt),
          ),
        );
      }
    });

    return restaurants;
  }

  Future<List<Restaurant>> fetchMultirestRestaurants() async {
    final response = await http.get(Uri.parse('http://multirest.eu/meals.php'));
    final mainDoc = parse(response.body);
    final institutionIds = <String>{};

    for (final a in mainDoc.querySelectorAll('a')) {
      final href = a.attributes['href'];
      if (href == null) {
        continue;
      }
      final match = RegExp(r'institution=(\d+)').firstMatch(href);

      if (match != null) {
        final id = match.group(1)!;
        institutionIds.add(id);
      }
    }

    const multirestInstitutions = {
      '1': Faculty.fcup,
      '2': Faculty.fep,
      '3': Faculty.feup,
      '7': Faculty.fpceup,
      '8': Faculty.fdup,
      '9': Faculty.fmdup,
      '10': Faculty.fmup,
    };

    final List<Restaurant> restaurants = [];
    for (final id in institutionIds) {
      final resp = await http.get(
        Uri.parse('http://multirest.eu/meals.php?institution=$id'),
      );
      final campusId = multirestInstitutions[id]?.campus.id ?? 0;
      final dayRestaurants = parseMultirestHtml(
        resp.body,
        'Institution $id',
        id,
      );

      restaurants.addAll(
        dayRestaurants.map(
          (r) => Restaurant(
            r.id,
            r.typePt,
            r.typeEn,
            r.namePt,
            r.nameEn,
            'lunch',
            campusId,
            r.reference,
            r.openingHours,
            r.email,
            meals: r.meals.toList(),
          ),
        ),
      );
    }
    return restaurants;
  }

  List<Restaurant> filterClosedRestaurants(List<Restaurant> restaurants) {
    final closedLabels = [
      'ENCERRADO',
      'FERIADO',
      'Unidade de Alimentação Encerrada Temporariamente',
    ];

    for (final restaurant in restaurants) {
      restaurant.meals.removeWhere(
        (meal) => closedLabels.contains(meal.namePt),
      );
    }
    restaurants.removeWhere((restaurant) => restaurant.meals.isEmpty);

    return restaurants;
  }

  Future<List<Restaurant>> getRestaurants(Session session) async {
    final restaurants =
        await fetchSASUPRestaurants() +
        await fetchSigarraRestaurants(session) +
        await fetchMultirestRestaurants();

    return filterClosedRestaurants(restaurants);
  }
}
