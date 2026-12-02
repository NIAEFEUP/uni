import 'package:uni/model/entities/course.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/news.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/entities/profile_info.dart';

typedef CacheJson = Map<String, dynamic>;

CacheJson encodeProfile(Profile profile) => {
  'name': profile.name,
  'email': profile.email,
  'printBalance': profile.printBalance,
  'feesBalance': profile.feesBalance,
  'feesLimit': profile.feesLimit?.toIso8601String(),
  'answeredPedagogicalSurveys': profile.answeredPedagogicalSurveys,
  'courses': profile.courses.map((course) => course.toJson()).toList(),
  'courseUnits': profile.courseUnits.map((unit) => unit.toJson()).toList(),
};

Profile decodeProfile(CacheJson json) =>
    Profile(
        name: json['name'] as String,
        email: json['email'] as String,
        printBalance: json['printBalance'] as String,
        feesBalance: json['feesBalance'] as String,
        feesLimit: DateTime.tryParse(json['feesLimit'] as String? ?? ''),
        answeredPedagogicalSurveys: json['answeredPedagogicalSurveys'] as bool,
        courses: (json['courses'] as List<dynamic>)
            .cast<CacheJson>()
            .map(Course.fromJson)
            .toList(),
      )
      ..courseUnits = (json['courseUnits'] as List<dynamic>)
          .cast<CacheJson>()
          .map(CourseUnit.fromJson)
          .toList();

CacheJson encodeProfileInfo(ProfileInfo info) =>
    Map<String, dynamic>.fromEntries(
      info.keymapValues().map((entry) => MapEntry(entry.$1, entry.$2)),
    );

ProfileInfo decodeProfileInfo(CacheJson json) => ProfileInfo.fromList([
  for (final name in [
    'profileInfo',
    'nationalities',
    'identification',
    'contacts',
    'addresses',
  ])
    (json[name] as Map<String, dynamic>).cast<String, String>(),
]);

CacheJson encodeNews(News item) => {
  'id': item.id,
  'title': item.title,
  'description': item.description,
  'image': item.image,
  'link': item.link,
};

News decodeNews(CacheJson json) => News(
  id: json['id'] as int,
  title: json['title'] as String,
  description: json['description'] as String,
  image: json['image'] as String,
  link: json['link'] as String,
);
