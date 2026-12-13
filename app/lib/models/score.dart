class Score {
  static const none = Score();

  final double points;
  final int expected;
  final int followed;
  final int done;
  final int partial;
  final int missed;

  const Score({
    this.points = 0,
    this.expected = 0,
    this.followed = 0,
    this.done = 0,
    this.partial = 0,
    this.missed = 0,
  });

  bool get isEmpty => expected == 0;
  double get ratio => isEmpty ? 0 : points / expected;
  String get percent => isEmpty ? '–' : '${(ratio * 100).round()}%';

  Score operator +(Score other) => Score(
        points: points + other.points,
        expected: expected + other.expected,
        followed: followed + other.followed,
        done: done + other.done,
        partial: partial + other.partial,
        missed: missed + other.missed,
      );
}
