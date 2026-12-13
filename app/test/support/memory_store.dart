import 'package:habit_tracker/models/day.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/storage/habit_store.dart';

class MemoryStore implements HabitStore {
  final Map<int, Habit> habits;
  final settings = <String, String>{};

  MemoryStore([Iterable<Habit> habits = const []])
      : habits = {for (final habit in habits) habit.id: habit};

  @override
  Future<List<Habit>> loadAll() async => habits.values.toList();

  @override
  Future<void> save(Habit habit) async => habits[habit.id] = habit;

  @override
  Future<void> replaceAll(Iterable<Habit> replacements) async {
    habits.clear();
    for (final habit in replacements) {
      habits[habit.id] = habit;
    }
  }

  @override
  Future<void> saveMark(int habitId, Day day, Mark? mark) async =>
      habits[habitId] = habits[habitId]!.withMark(day, mark);

  @override
  Future<void> delete(int habitId) async => habits.remove(habitId);

  @override
  Future<String?> readSetting(String key) async => settings[key];

  @override
  Future<void> writeSetting(String key, String value) async => settings[key] = value;
}
