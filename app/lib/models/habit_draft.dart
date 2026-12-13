import 'day.dart';
import 'habit.dart';
import 'schedule.dart';

class HabitDraft {
  final String name;
  final Schedule schedule;
  final Day start;
  final Day? end;
  final int? reminderMinutes;

  const HabitDraft({
    required this.name,
    required this.schedule,
    required this.start,
    this.end,
    this.reminderMinutes,
  });

  String? problem(Day today, [Habit? habit]) {
    final isStartOpen = habit == null || habit.canMoveStart(today);
    final isEndChanged = habit == null || end != habit.current.end;
    if (name.trim().isEmpty) return 'Give the habit a name.';
    if (schedule case Weekdays(days: [])) return 'Pick at least one weekday.';
    if (isStartOpen && start < today) return 'The start date can’t be in the past.';
    if (isEndChanged && end != null && end! < today) return 'The end date can’t be in the past.';
    if (end != null && end! < start) return 'The end date is before the start date.';
    if (habit != null &&
        habit.hasEnded(today) &&
        !isEndChanged &&
        schedule != habit.current.schedule) {
      return 'This habit has ended. Set a new end date to resume it.';
    }
    return null;
  }
}
