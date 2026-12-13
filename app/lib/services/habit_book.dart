import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/day.dart';
import '../models/habit.dart';
import '../models/habit_draft.dart';
import '../models/mark.dart';
import '../storage/habit_store.dart';
import 'score_calculator.dart';

class HabitBook extends ChangeNotifier {
  final HabitStore _store;
  final Day Function() _clock;
  final _habits = SplayTreeMap<int, Habit>();

  HabitBook(this._store, {this._clock = Day.today});

  Day get today => _clock();
  Day get yesterday => today - 1;
  ScoreCalculator get scores => ScoreCalculator(today);
  List<Habit> get habits => List.unmodifiable(_habits.values);

  Habit? find(int id) => _habits[id];

  Future<void> load() async => _show(await _store.loadAll());

  Future<void> replaceAll(List<Habit> habits) async {
    await _store.replaceAll(habits);
    _show(habits);
  }

  void _show(List<Habit> habits) {
    _habits
      ..clear()
      ..addEntries(habits.map((habit) => MapEntry(habit.id, habit)));
    notifyListeners();
  }

  void refresh() => notifyListeners();

  bool canMark(Habit habit, Day day) =>
      (day == today || day == yesterday) && habit.targetOn(day) != null;

  /// Choosing the mark a day already has clears it.
  Future<void> toggleMark(int habitId, Day day, Mark mark) async {
    final habit = _habits[habitId];
    if (habit == null || !canMark(habit, day)) return;
    final updated = habit.marks[day] == mark ? null : mark;
    _habits[habitId] = habit.withMark(day, updated);
    notifyListeners();
    await _store.saveMark(habitId, day, updated);
  }

  Future<Habit> add(HabitDraft draft) async {
    final habit = Habit.fromDraft(DateTime.now().microsecondsSinceEpoch, draft);
    await _put(habit);
    return habit;
  }

  Future<void> revise(Habit habit, HabitDraft draft) => _put(habit.revised(draft, today));

  Future<void> extend(Habit habit, int days) => _put(habit.extendedBy(days, today));

  /// Puts back an earlier version of a habit, keeping marks made since.
  Future<void> restore(Habit earlier) =>
      _put(earlier.withMarks(_habits[earlier.id]?.marks ?? earlier.marks));

  Future<void> remove(Habit habit) async {
    await _store.delete(habit.id);
    _habits.remove(habit.id);
    notifyListeners();
  }

  Future<void> _put(Habit habit) async {
    await _store.save(habit);
    _habits[habit.id] = habit;
    notifyListeners();
  }
}
