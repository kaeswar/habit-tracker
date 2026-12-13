import 'day.dart';
import 'habit_draft.dart';
import 'mark.dart';
import 'phase.dart';
import 'schedule.dart';
import 'target.dart';

class Habit {
  final int id;
  final String name;
  final int? reminderMinutes;
  final List<Phase> phases;
  final Map<Day, Mark> marks;

  const Habit({
    required this.id,
    required this.name,
    this.reminderMinutes,
    required this.phases,
    this.marks = const {},
  });

  factory Habit.fromDraft(int id, HabitDraft draft) => Habit(
        id: id,
        name: draft.name.trim(),
        reminderMinutes: draft.reminderMinutes,
        phases: [Phase(start: draft.start, end: draft.end, schedule: draft.schedule)],
      );

  Phase get current => phases.last;
  Day get start => phases.first.start;

  String get unit => phases.any((phase) => phase.schedule is TimesPerWeek) ? 'Times' : 'Days';

  bool hasEnded(Day today) => current.end != null && current.end! < today;
  bool canMoveStart(Day today) => phases.length == 1 && start >= today;

  Target? targetOn(Day day) {
    for (final phase in phases) {
      if (phase.covers(day)) return phase.targetOn(day);
    }
    return null;
  }

  Day? nextDueAfter(Day day) {
    for (var next = day + 1; next <= Day.latest(day, current.start) + 31; next += 1) {
      if (targetOn(next) != null) return next;
    }
    return null;
  }

  Iterable<Mark> marksIn(Target target) sync* {
    for (var day = target.from; day <= target.to; day += 1) {
      final mark = marks[day];
      if (mark != null) yield mark;
    }
  }

  double pointsIn(Target target) =>
      marksIn(target).fold(0, (sum, mark) => sum + mark.points);

  Habit withMark(Day day, Mark? mark) {
    final updated = {...marks};
    mark == null ? updated.remove(day) : updated[day] = mark;
    return _copy(marks: updated);
  }

  Habit withMarks(Map<Day, Mark> marks) => _copy(marks: marks);

  Habit revised(HabitDraft draft, Day today) => Habit(
        id: id,
        name: draft.name.trim(),
        reminderMinutes: draft.reminderMinutes,
        phases: _revisedPhases(draft, today),
        marks: marks,
      );

  Habit extendedBy(int days, Day today) {
    final end = current.end;
    if (end == null) return this;
    if (hasEnded(today)) {
      return _copy(phases: [
        ...phases,
        Phase(start: today, end: today + (days - 1), schedule: current.schedule),
      ]);
    }
    return _copy(phases: [..._earlier, current.endingOn(end + days)]);
  }

  List<Phase> get _earlier => phases.sublist(0, phases.length - 1);

  List<Phase> _revisedPhases(HabitDraft draft, Day today) {
    Phase startingOn(Day start) => Phase(start: start, end: draft.end, schedule: draft.schedule);

    if (canMoveStart(today)) return [startingOn(draft.start)];
    if (hasEnded(today)) {
      return draft.end == current.end ? phases : [...phases, startingOn(today)];
    }
    if (draft.schedule == current.schedule) return [..._earlier, current.endingOn(draft.end)];
    if (current.start >= today) return [..._earlier, startingOn(current.start)];
    return [..._earlier, current.endingOn(today - 1), startingOn(today)];
  }

  Habit _copy({List<Phase>? phases, Map<Day, Mark>? marks}) => Habit(
        id: id,
        name: name,
        reminderMinutes: reminderMinutes,
        phases: phases ?? this.phases,
        marks: marks ?? this.marks,
      );
}
