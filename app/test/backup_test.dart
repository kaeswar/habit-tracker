import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/services/backup_codec.dart';
import 'package:habit_tracker/services/score_calculator.dart';

import 'support/samples.dart';

void main() {
  const codec = BackupCodec();

  test('a backup restores everything', () {
    final habits = sampleHabits();
    final restored = codec.decode(codec.encode(habits));
    expect(codec.encode(restored), codec.encode(habits));
    for (final (index, habit) in habits.indexed) {
      expect(restored[index].marks, habit.marks);
      expect(ScoreCalculator(sunday).of(restored[index]).points,
          ScoreCalculator(sunday).of(habit).points);
    }
  });

  test('other files are refused with a clear message', () {
    void refuses(String text, String message) => expect(() => codec.decode(text),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains(message))));

    refuses('hello', 'isn’t a habit backup');
    refuses('[]', 'isn’t a habit backup');
    refuses('{"app":"other"}', 'isn’t a habit backup');
    refuses('{"app":"ks-habit-tracker","version":2,"habits":[]}', 'newer version');
    refuses('{"app":"ks-habit-tracker","version":1,"habits":[{"id":1}]}', 'damaged');
    refuses(
        '{"app":"ks-habit-tracker","version":1,"habits":[{"id":1,"name":"a","phases":[],"marks":{}}]}',
        'damaged');
  });
}
