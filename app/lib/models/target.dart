import 'day.dart';

/// What a schedule asks for over a stretch of days: one day, or one week.
class Target {
  final Day from;
  final Day to;
  final int goal;
  final bool isWeekly;

  const Target.day(Day day)
      : from = day,
        to = day,
        goal = 1,
        isWeekly = false;

  const Target.week(this.from, this.to, this.goal) : isWeekly = true;
}
