import 'dart:collection';

import '../models/day.dart';
import '../models/habit.dart';
import '../models/reminder.dart';

/// Works out which reminders are still needed, one per time of day.
class ReminderPlanner {
  static const daysAhead = 30;

  const ReminderPlanner();

  List<Reminder> plan(Iterable<Habit> habits, DateTime now) {
    final today = Day.of(now);
    final names = SplayTreeMap<DateTime, List<String>>();
    for (final habit in habits) {
      final minutes = habit.reminderMinutes;
      if (minutes == null) continue;
      for (var day = today; day < today + daysAhead; day += 1) {
        final time = DateTime(day.date.year, day.date.month, day.date.day, 0, minutes);
        if (time.isAfter(now) && _needsCheckIn(habit, day)) {
          names.putIfAbsent(time, () => []).add(habit.name);
        }
      }
    }
    return [for (final MapEntry(:key, :value) in names.entries) Reminder(key, value)];
  }

  bool _needsCheckIn(Habit habit, Day day) {
    final target = habit.targetOn(day);
    if (target == null || habit.marks.containsKey(day)) return false;
    return habit.pointsIn(target) < target.goal;
  }
}
