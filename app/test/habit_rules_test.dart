import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/day.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/models/habit_draft.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/models/phase.dart';
import 'package:habit_tracker/models/schedule.dart';
import 'package:habit_tracker/models/score.dart';
import 'package:habit_tracker/services/score_calculator.dart';

void main() {
  final monday = Day.of(DateTime(2026, 12, 7));
  const done = Mark.done, partial = Mark.partial, missed = Mark.missed;

  Habit habit(Schedule schedule, Day start, {Day? end, Map<int, Mark> marks = const {}}) => Habit(
        id: 1,
        name: 'Habit',
        phases: [Phase(start: start, end: end, schedule: schedule)],
        marks: {for (final MapEntry(:key, :value) in marks.entries) start + key: value},
      );

  HabitDraft draftOf(Habit habit, {Schedule? schedule, Day? Function()? end}) => HabitDraft(
        name: habit.name,
        schedule: schedule ?? habit.current.schedule,
        start: habit.start,
        end: end == null ? habit.current.end : end(),
      );

  Score score(Habit habit, Day today) => ScoreCalculator(today).of(habit);

  test('days convert to dates and weekdays', () {
    expect(monday.weekday, DateTime.monday);
    expect((monday + 6).monday, monday);
    expect(Day.of(DateTime(2026, 12, 7, 23, 59)), monday);
    expect(Day.of(DateTime(2028, 3, 1)).since(Day.of(DateTime(2028, 2, 28))), 2);
  });

  group('daily', () {
    test('blank past days are missed and partial is worth half', () {
      final result = score(habit(const Daily(), monday, marks: {0: done, 1: partial, 2: missed}), monday + 4);
      expect(result.points, 1.5);
      expect(result.expected, 4);
      expect((result.done, result.partial, result.missed), (1, 1, 2));
      expect(result.followed, 1);
      expect(result.percent, '38%');
    });

    test('today only counts once logged', () {
      expect(score(habit(const Daily(), monday), monday).isEmpty, isTrue);
      expect(score(habit(const Daily(), monday, marks: {0: missed}), monday).expected, 1);
    });

    test('nothing counts after the end date or before the start', () {
      expect(score(habit(const Daily(), monday, end: monday + 2), monday + 20).expected, 3);
      expect(score(habit(const Daily(), monday + 5), monday).isEmpty, isTrue);
    });

    test('a date range limits what is counted', () {
      final result = ScoreCalculator(monday + 10)
          .of(habit(const Daily(), monday), from: monday + 2, to: monday + 4);
      expect(result.expected, 3);
    });
  });

  test('weekdays ignore the other days', () {
    final result = score(habit(Weekdays([5, 1, 3]), monday, marks: {0: done, 1: done, 2: done}), monday + 7);
    expect((result.done, result.expected, result.missed), (2, 3, 1));
  });

  test('every N days counts from the start date', () {
    final result = score(habit(const EveryNDays(3), monday, marks: {0: done, 3: partial}), monday + 7);
    expect((result.points, result.expected, result.missed), (1.5, 3, 1));
  });

  group('times a week', () {
    const thrice = TimesPerWeek(3);

    test('is not scored until the week is over', () {
      final run = habit(thrice, monday, marks: {0: done, 1: done});
      expect(score(run, monday + 6).isEmpty, isTrue);
      expect(score(run, monday + 7).expected, 3);
      expect(score(run, monday + 7).missed, 1);
    });

    test('extra sessions are capped at the goal', () {
      final result = score(habit(thrice, monday, marks: {0: done, 1: done, 2: done, 3: done}), monday + 7);
      expect((result.percent, result.followed, result.done), ('100%', 3, 4));
    });

    test('a short first week asks for proportionally less', () {
      expect(score(habit(thrice, monday + 4), monday + 7).expected, 1);
      expect(score(habit(thrice, monday + 6), monday + 7).isEmpty, isTrue);
    });
  });

  group('editing', () {
    test('a new schedule leaves past results alone', () {
      final today = monday + 3;
      final before = habit(const Daily(), monday, marks: {0: done});
      final after = before.revised(draftOf(before, schedule: const EveryNDays(5)), today);
      expect(after.phases.length, 2);
      expect(score(after, today).expected, score(before, today).expected);
      expect(after.targetOn(today), isNotNull);
      expect(after.targetOn(today + 1), isNull);
    });

    test('changing the schedule twice in a day does not pile up phases', () {
      final today = monday + 3;
      final once = habit(const Daily(), monday);
      final twice = once
          .revised(draftOf(once, schedule: const EveryNDays(5)), today)
          .revised(draftOf(once, schedule: const TimesPerWeek(2)), today);
      expect(twice.phases.length, 2);
      expect(twice.current.schedule, const TimesPerWeek(2));
    });

    test('extending an active habit moves its end date', () {
      final extended = habit(const Daily(), monday, end: monday + 5).extendedBy(30, monday + 2);
      expect(extended.phases.single.end, monday + 35);
    });

    test('resuming an ended habit does not count the gap', () {
      final today = monday + 10;
      final resumed = habit(const Daily(), monday, end: monday + 2).extendedBy(30, today);
      expect(resumed.targetOn(monday + 5), isNull);
      expect(resumed.current.start, today);
      expect(resumed.current.end, today + 29);
      expect(score(resumed, today + 1).expected, 4);
    });

    test('renaming an ended habit does not resume it', () {
      final ended = habit(const Daily(), monday, end: monday + 2);
      expect(ended.revised(draftOf(ended), monday + 10).hasEnded(monday + 10), isTrue);
    });
  });

  group('validation', () {
    final today = monday + 10;
    HabitDraft draft({String name = 'Read', Schedule schedule = const Daily(), Day? start, Day? end}) =>
        HabitDraft(name: name, schedule: schedule, start: start ?? today, end: end);

    test('accepts a sensible new habit', () {
      expect(draft().problem(today), isNull);
      expect(draft(end: today).problem(today), isNull);
    });

    test('rejects bad input', () {
      expect(draft(name: '  ').problem(today), contains('name'));
      expect(draft(schedule: Weekdays([])).problem(today), contains('weekday'));
      expect(draft(start: today - 1).problem(today), contains('start date'));
      expect(draft(start: today + 5, end: today + 1).problem(today), contains('before the start'));
    });

    test('an ended habit needs a new end date before its schedule can change', () {
      final ended = habit(const Daily(), monday, end: monday + 2);
      expect(draftOf(ended).problem(today, ended), isNull);
      expect(draftOf(ended, schedule: const EveryNDays(2)).problem(today, ended), contains('ended'));
      expect(draftOf(ended, schedule: const EveryNDays(2), end: () => null).problem(today, ended), isNull);
    });
  });

  test('schedules survive being saved', () {
    for (final schedule in [const Daily(), Weekdays([1, 3]), const EveryNDays(4), const TimesPerWeek(2)]) {
      expect(Schedule.decode(schedule.code), schedule);
    }
  });

  test('the next due day is found', () {
    expect(habit(Weekdays([1]), monday).nextDueAfter(monday), monday + 7);
    expect(habit(const Daily(), monday + 90).nextDueAfter(monday), monday + 90);
    expect(habit(const Daily(), monday, end: monday).nextDueAfter(monday), isNull);
  });
}
