import 'dart:math';

import 'package:habit_tracker/models/day.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/models/phase.dart';
import 'package:habit_tracker/models/schedule.dart';

final sunday = Day.of(DateTime(2026, 12, 13));

List<Habit> sampleHabits() {
  final random = Random(7);

  Habit sample(int id, String name, Schedule schedule, int daysAgo, {Day? end, double rate = 0.75}) {
    final phase = Phase(start: sunday - daysAgo, end: end, schedule: schedule);
    return Habit(id: id, name: name, phases: [phase], marks: {
      for (var day = phase.start; day < sunday - 1; day += 1)
        if (phase.targetOn(day) != null && random.nextDouble() < rate)
          day: random.nextDouble() < 0.85 ? Mark.done : Mark.partial,
    });
  }

  return [
    sample(1, 'Read 20 minutes', const Daily(), 52, rate: 0.85),
    sample(2, 'Meditate', const Daily(), 38, end: sunday + 27),
    sample(3, 'Gym', Weekdays([1, 3, 5]), 45),
    sample(4, 'Run', const TimesPerWeek(3), 41, rate: 0.42),
    sample(5, 'Water the plants', const EveryNDays(3), 30, rate: 0.9),
    sample(6, 'No sugar', const Daily(), 35, end: sunday - 6),
  ];
}
