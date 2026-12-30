import 'package:flutter_test/flutter_test.dart';
import 'package:uni/model/entities/faculty_service.dart';

Map<String, dynamic> _slot(String day, String start, String end) => {
  'dayOfWeek': day,
  'startTime': start,
  'endTime': end,
};

void main() {
  group('FacultyService', () {
    test('reads a service from the NIddle response', () {
      final service = FacultyService.fromJson({
        'id': '123e4567-e89b-12d3-a456-426614174000',
        'name': 'Biblioteca',
        'email': 'biblioteca@fe.up.pt',
        'location': 'Edifício da Biblioteca',
        'phoneNumber': '+351 225 081 442',
        'schedule': [
          _slot('Monday', '08:30:00', '19:30:00'),
          _slot('Friday', '08:30:00', '19:30:00'),
        ],
        'faculty': {'id': 'f1', 'name': 'FEUP', 'acronym': 'FEUP'},
        'course': null,
      });

      expect(service.name, 'Biblioteca');
      expect(service.email, 'biblioteca@fe.up.pt');
      expect(service.location, 'Edifício da Biblioteca');
      expect(service.phoneNumber, '+351 225 081 442');
      expect(service.schedule, hasLength(2));
      expect(service.schedule.first.dayOfWeek, DateTime.monday);
      expect(service.schedule.last.dayOfWeek, DateTime.friday);
    });

    test('treats missing or empty optional fields as null', () {
      final service = FacultyService.fromJson({
        'name': 'Serviços Académicos',
        'email': '',
        'location': null,
      });

      expect(service.email, isNull);
      expect(service.location, isNull);
      expect(service.phoneNumber, isNull);
      expect(service.schedule, isEmpty);
      expect(service.weeklySchedule((day) => '$day'), isEmpty);
    });

    test('returns the hours of a given day, ordered by time', () {
      final service = FacultyService.fromJson({
        'name': 'Reprografia',
        'schedule': [
          _slot('Monday', '12:30:00', '18:00:00'),
          _slot('Monday', '09:00:00', '11:30:00'),
          _slot('Friday', '09:00:00', '13:00:00'),
        ],
      });

      expect(service.openingHoursOn(DateTime.monday), [
        '9:00h - 11:30h',
        '12:30h - 18:00h',
      ]);
      expect(service.openingHoursOn(DateTime.friday), ['9:00h - 13:00h']);
      expect(service.openingHoursOn(DateTime.sunday), isEmpty);
    });

    test('groups consecutive days with the same hours', () {
      const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final service = FacultyService.fromJson({
        'name': 'Biblioteca',
        'schedule': [
          for (final day in ['Monday', 'Tuesday', 'Wednesday', 'Thursday'])
            _slot(day, '09:00:00', '17:00:00'),
          _slot('Friday', '09:00:00', '13:00:00'),
        ],
      });

      expect(service.weeklySchedule((day) => names[day - 1]), [
        'Mon - Thu: 9:00h - 17:00h',
        'Fri: 9:00h - 13:00h',
      ]);
    });
  });
}
