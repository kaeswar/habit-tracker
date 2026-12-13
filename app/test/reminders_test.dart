import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/alert_style.dart';
import 'package:habit_tracker/models/day.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/models/phase.dart';
import 'package:habit_tracker/models/schedule.dart';
import 'package:habit_tracker/services/alert_choice.dart';
import 'package:habit_tracker/services/habit_book.dart';
import 'package:habit_tracker/services/reminder_planner.dart';
import 'package:habit_tracker/services/reminder_service.dart';

import 'support/fakes.dart';
import 'support/memory_store.dart';

void main() {
  final monday = Day.of(DateTime(2026, 12, 7));
  final mondayNoon = DateTime(2026, 12, 7, 12);
  const evening = 20 * 60;

  Habit habit(Schedule schedule,
          {int id = 1, String name = 'Read', int? at = evening, Day? end, Map<Day, Mark> marks = const {}}) =>
      Habit(
        id: id,
        name: name,
        reminderMinutes: at,
        phases: [Phase(start: monday, end: end, schedule: schedule)],
        marks: marks,
      );

  List<int> daysOf(Habit habit, [DateTime? now]) => const ReminderPlanner()
      .plan([habit], now ?? mondayNoon)
      .map((reminder) => Day.of(reminder.time).since(monday))
      .toList();

  test('rings on due days only, until the end date', () {
    expect(daysOf(habit(Weekdays([1, 3]), end: monday + 9)), [0, 2, 7, 9]);
    expect(daysOf(habit(const Daily())).length, ReminderPlanner.daysAhead);
    expect(daysOf(habit(const Daily(), at: null)), isEmpty);
  });

  test('skips a time that has passed and a day already logged', () {
    expect(daysOf(habit(const Daily(), at: 60, end: monday + 1)), [1]);
    expect(daysOf(habit(const Daily(), end: monday + 1, marks: {monday: Mark.missed})), [1]);
  });

  test('a weekly habit stops ringing once the week’s goal is met', () {
    final run = habit(const TimesPerWeek(2),
        end: monday + 7, marks: {monday: Mark.done, monday + 1: Mark.done});
    expect(daysOf(run, DateTime(2026, 12, 8, 12)), isEmpty);
    expect(daysOf(habit(const TimesPerWeek(2), end: monday + 6, marks: {monday: Mark.done})),
        [1, 2, 3, 4, 5, 6]);
  });

  test('habits at the same time share one notification', () {
    final plan = const ReminderPlanner().plan([
      habit(const Daily(), end: monday),
      habit(const Daily(), id: 2, name: 'Walk', end: monday),
    ], mondayNoon);
    expect(plan.single.title, '2 habits to check in');
    expect(plan.single.body, 'Read, Walk');
  });

  test('the phone follows every change, touching only what changed', () async {
    final store = MemoryStore([
      habit(const Daily(), end: monday + 1),
      habit(const Daily(), id: 2, name: 'Walk', end: monday),
    ]);
    final notifier = FakeNotifier();
    final book = HabitBook(store, clock: () => monday);
    await book.load();
    await ReminderService(book, AlertChoice(store), notifier, clock: () => mondayNoon).start();
    expect(notifier.summary, ['7 20:0 Read+Walk', '8 20:0 Read']);

    notifier.scheduleCalls = 0;
    await book.toggleMark(1, monday, Mark.done);
    await pumpEventQueue();
    expect(notifier.summary, ['7 20:0 Walk', '8 20:0 Read']);
    expect(notifier.scheduleCalls, 1);

    await book.toggleMark(2, monday, Mark.partial);
    await pumpEventQueue();
    expect(notifier.summary, ['8 20:0 Read']);

    await book.toggleMark(2, monday, Mark.partial);
    await book.remove(book.find(1)!);
    await pumpEventQueue();
    expect(notifier.summary, ['7 20:0 Walk']);
  });

  test('a new alert style is remembered and reaches every reminder already set', () async {
    final store = MemoryStore([habit(const Daily(), end: monday + 2)]);
    final notifier = FakeNotifier();
    final book = HabitBook(store, clock: () => monday);
    final alert = AlertChoice(store);
    await book.load();
    await ReminderService(book, alert, notifier, clock: () => mondayNoon).start();
    expect(notifier.styles.values, List.filled(3, AlertStyle.standard));

    await alert.choose(AlertStyle.alarm);
    await pumpEventQueue();
    expect(notifier.styles.values, List.filled(3, AlertStyle.alarm));
    expect(notifier.scheduled.length, 3);

    final reopened = AlertChoice(store);
    await reopened.load();
    expect(reopened.value, AlertStyle.alarm);
  });
}
