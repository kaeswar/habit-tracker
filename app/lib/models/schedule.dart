import 'day.dart';
import 'target.dart';

sealed class Schedule {
  const Schedule();

  factory Schedule.decode(String code) {
    final [kind, ...values] = code.split(':');
    return switch (kind) {
      'daily' => const Daily(),
      'weekdays' => Weekdays(values.single.split(',').map(int.parse)),
      'every' => EveryNDays(int.parse(values.single)),
      'weekly' => TimesPerWeek(int.parse(values.single)),
      _ => throw FormatException('Unknown schedule', code),
    };
  }

  String get code;
  String get label;

  Target? targetOn(Day day, {required Day start, Day? end});

  @override
  bool operator ==(Object other) => other is Schedule && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

class Daily extends Schedule {
  const Daily();

  @override
  String get code => 'daily';

  @override
  String get label => 'Every day';

  @override
  Target? targetOn(Day day, {required Day start, Day? end}) => Target.day(day);
}

class Weekdays extends Schedule {
  static const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final List<int> days;

  Weekdays(Iterable<int> days) : days = List.unmodifiable(days.toList()..sort());

  @override
  String get code => 'weekdays:${days.join(',')}';

  @override
  String get label => days.map((day) => names[day - 1]).join(', ');

  @override
  Target? targetOn(Day day, {required Day start, Day? end}) =>
      days.contains(day.weekday) ? Target.day(day) : null;
}

class EveryNDays extends Schedule {
  static const min = 2;
  static const max = 30;

  final int interval;

  const EveryNDays(this.interval);

  @override
  String get code => 'every:$interval';

  @override
  String get label => interval == 2 ? 'Every other day' : 'Every $interval days';

  @override
  Target? targetOn(Day day, {required Day start, Day? end}) =>
      day.since(start) % interval == 0 ? Target.day(day) : null;
}

class TimesPerWeek extends Schedule {
  static const min = 1;
  static const max = 6;

  final int times;

  const TimesPerWeek(this.times);

  @override
  String get code => 'weekly:$times';

  @override
  String get label => times == 1 ? 'Once a week' : '$times times a week';

  /// A week cut short by the start or end date asks for proportionally less.
  @override
  Target? targetOn(Day day, {required Day start, Day? end}) {
    final from = Day.latest(day.monday, start);
    final to = Day.earliest(day.monday + 6, end);
    return Target.week(from, to, (times * (to.since(from) + 1) / 7).round());
  }
}
