import 'dart:math';

import '../models/day.dart';
import '../models/habit.dart';
import '../models/mark.dart';
import '../models/score.dart';
import '../models/target.dart';

class ScoreCalculator {
  final Day today;

  const ScoreCalculator(this.today);

  Score of(Habit habit, {Day? from, Day? to}) {
    final last = Day.earliest(today, to);
    return habit.phases
        .expand((phase) => phase.targetsUntil(last))
        .where((target) => (from == null || target.to >= from) && target.to <= last)
        .where((target) => _isSettled(habit, target))
        .map((target) => _scoreTarget(habit, target))
        .fold(Score.none, (sum, score) => sum + score);
  }

  Score ofAll(Iterable<Habit> habits, {Day? from, Day? to}) => habits
      .map((habit) => of(habit, from: from, to: to))
      .fold(Score.none, (sum, score) => sum + score);

  bool _isSettled(Habit habit, Target target) =>
      target.to < today || (!target.isWeekly && habit.marks.containsKey(target.to));

  Score _scoreTarget(Habit habit, Target target) {
    if (target.goal == 0) return Score.none;
    final marks = habit.marksIn(target).toList();
    final done = marks.where((mark) => mark == Mark.done).length;
    final partial = marks.where((mark) => mark == Mark.partial).length;
    return Score(
      points: min(target.goal.toDouble(), habit.pointsIn(target)),
      expected: target.goal,
      followed: min(target.goal, done),
      done: done,
      partial: partial,
      missed: max(0, target.goal - done - partial),
    );
  }
}
