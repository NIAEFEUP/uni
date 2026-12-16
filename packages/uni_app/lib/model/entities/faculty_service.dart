class FacultyService {
  const FacultyService({
    required this.name,
    this.email,
    this.location,
    this.phoneNumber,
    this.schedule = const [],
  });

  factory FacultyService.fromJson(Map<String, dynamic> json) {
    final schedule = (json['schedule'] as List<dynamic>? ?? const [])
        .map((item) => ServiceSchedule.fromJson(item as Map<String, dynamic>))
        .toList();

    return FacultyService(
      name: json['name'] as String? ?? '',
      email: _nonEmpty(json['email']),
      location: _nonEmpty(json['location']),
      phoneNumber: _nonEmpty(json['phoneNumber']),
      schedule: schedule,
    );
  }

  final String name;
  final String? email;
  final String? location;
  final String? phoneNumber;
  final List<ServiceSchedule> schedule;

  List<String> openingHoursOn(int weekday) {
    final slots = schedule.where((slot) => slot.dayOfWeek == weekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return slots.map((slot) => slot.formattedInterval).toList();
  }

  List<String> weeklySchedule(String Function(int weekday) dayName) {
    final lines = <String>[];
    var day = DateTime.monday;
    while (day <= DateTime.sunday) {
      final hours = openingHoursOn(day);
      if (hours.isEmpty) {
        day++;
        continue;
      }
      var lastDay = day;
      while (lastDay < DateTime.sunday &&
          openingHoursOn(lastDay + 1).join() == hours.join()) {
        lastDay++;
      }
      final days = lastDay == day
          ? dayName(day)
          : '${dayName(day)} - ${dayName(lastDay)}';
      lines.add('$days: ${hours.join(', ')}');
      day = lastDay + 1;
    }
    return lines;
  }

  static String? _nonEmpty(Object? value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class ServiceSchedule {
  const ServiceSchedule({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory ServiceSchedule.fromJson(Map<String, dynamic> json) {
    return ServiceSchedule(
      dayOfWeek: _parseDay(json['dayOfWeek'] as String?),
      startTime: _normalizeTime(json['startTime'] as String? ?? ''),
      endTime: _normalizeTime(json['endTime'] as String? ?? ''),
    );
  }

  final int dayOfWeek;

  final String startTime;

  final String endTime;

  String get formattedInterval =>
      '${_displayTime(startTime)}h - ${_displayTime(endTime)}h';

  static const _days = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  static int _parseDay(String? day) {
    final index = _days.indexOf(day?.toLowerCase() ?? '');
    return index == -1 ? DateTime.monday : index + 1;
  }

  static String _normalizeTime(String time) {
    final parts = time.split(':');
    if (parts.length < 2) {
      return time;
    }
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }

  static String _displayTime(String time) =>
      time.startsWith('0') && time.length == 5 ? time.substring(1) : time;
}
