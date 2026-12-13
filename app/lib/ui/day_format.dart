import '../models/day.dart';

extension DayFormat on Day {
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  String get monthName => _months[date.month - 1];
  String get weekdayName => _weekdays[weekday - 1];
  String get shortMonth => monthName.substring(0, 3);
  String get short => '${date.day} $shortMonth';
  String get full => '$short ${date.year}';
  String get shortWithWeekday => '${weekdayName.substring(0, 3)} $short';
  String get long => '$weekdayName ${date.day} $monthName';
}

String formatMinutes(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';
