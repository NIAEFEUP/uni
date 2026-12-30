import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/fetchers/campus/niddle_services_fetcher.dart';
import 'package:uni/model/entities/faculty_service.dart';

class ServicesQuery {
  const ServicesQuery({required this.facultyAcronym, this.courseId});

  static const feup = ServicesQuery(facultyAcronym: 'FEUP');

  final String facultyAcronym;
  final String? courseId;

  @override
  bool operator ==(Object other) =>
      other is ServicesQuery &&
      other.facultyAcronym == facultyAcronym &&
      other.courseId == courseId;

  @override
  int get hashCode => Object.hash(facultyAcronym, courseId);
}

final niddleServicesFetcherProvider = Provider<NiddleServicesFetcher>(
  (ref) => NiddleServicesFetcher(),
);

final facultyServicesProvider =
    FutureProvider.family<List<FacultyService>, ServicesQuery>((ref, query) {
      return ref
          .watch(niddleServicesFetcherProvider)
          .getServices(
            facultyAcronym: query.facultyAcronym,
            courseId: query.courseId,
          );
    });
