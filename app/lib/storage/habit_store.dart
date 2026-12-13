import '../models/day.dart';
import '../models/habit.dart';
import '../models/mark.dart';

abstract interface class HabitStore {
  Future<List<Habit>> loadAll();
  Future<void> save(Habit habit);
  Future<void> replaceAll(Iterable<Habit> habits);
  Future<void> saveMark(int habitId, Day day, Mark? mark);
  Future<void> delete(int habitId);

  Future<String?> readSetting(String key);
  Future<void> writeSetting(String key, String value);
}
