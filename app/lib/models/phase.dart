import 'day.dart';
import 'schedule.dart';
import 'target.dart';

/// A stretch of a habit's life under one schedule. Changing the schedule or
/// resuming an ended habit adds a phase, so past results never change.
class Phase {
  final Day start;
  final Day? end;
  final Schedule schedule;

  const Phase({required this.start, this.end, required this.schedule});

  bool covers(Day day) => day >= start && (end == null || day <= end!);

  Target? targetOn(Day day) =>
      covers(day) ? schedule.targetOn(day, start: start, end: end) : null;

  Iterable<Target> targetsUntil(Day last) sync* {
    final limit = Day.earliest(last, end);
    for (var day = start; day <= limit;) {
      final target = targetOn(day);
      if (target != null) yield target;
      day = (target?.to ?? day) + 1;
    }
  }

  Phase endingOn(Day? end) => Phase(start: start, end: end, schedule: schedule);
}
