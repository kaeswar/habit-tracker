import 'package:sqflite/sqflite.dart';

import '../models/day.dart';
import '../models/habit.dart';
import '../models/mark.dart';
import '../models/phase.dart';
import '../models/schedule.dart';
import 'habit_store.dart';

class SqliteHabitStore implements HabitStore {
  static const _version = 1;

  final Database _db;

  SqliteHabitStore._(this._db);

  static Future<SqliteHabitStore> open(DatabaseFactory factory, String path) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createTables,
      ),
    );
    return SqliteHabitStore._(db);
  }

  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        reminder_minutes INTEGER
      )''');
    await db.execute('''
      CREATE TABLE phases (
        habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
        start_day INTEGER NOT NULL,
        end_day INTEGER,
        schedule TEXT NOT NULL,
        PRIMARY KEY (habit_id, start_day)
      )''');
    await db.execute('''
      CREATE TABLE marks (
        habit_id INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
        day INTEGER NOT NULL,
        mark TEXT NOT NULL,
        PRIMARY KEY (habit_id, day)
      )''');
    await db.execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
  }

  Future<void> close() => _db.close();

  @override
  Future<List<Habit>> loadAll() async {
    final habits = await _db.query('habits', orderBy: 'id');
    final phases = <int, List<Phase>>{};
    for (final row in await _db.query('phases', orderBy: 'start_day')) {
      phases.putIfAbsent(row['habit_id'] as int, () => []).add(_phaseFrom(row));
    }
    final marks = <int, Map<Day, Mark>>{};
    for (final row in await _db.query('marks')) {
      marks.putIfAbsent(row['habit_id'] as int, () => {})[Day(row['day'] as int)] =
          Mark.values.byName(row['mark'] as String);
    }
    return [
      for (final row in habits)
        Habit(
          id: row['id'] as int,
          name: row['name'] as String,
          reminderMinutes: row['reminder_minutes'] as int?,
          phases: phases[row['id']]!,
          marks: marks[row['id']] ?? const {},
        ),
    ];
  }

  Phase _phaseFrom(Map<String, Object?> row) {
    final end = row['end_day'] as int?;
    return Phase(
      start: Day(row['start_day'] as int),
      end: end == null ? null : Day(end),
      schedule: Schedule.decode(row['schedule'] as String),
    );
  }

  @override
  Future<void> save(Habit habit) => _db.transaction((txn) async {
        await txn.delete('habits', where: 'id = ?', whereArgs: [habit.id]);
        await _insert(txn, habit);
      });

  @override
  Future<void> replaceAll(Iterable<Habit> habits) => _db.transaction((txn) async {
        await txn.delete('habits');
        for (final habit in habits) {
          await _insert(txn, habit);
        }
      });

  Future<void> _insert(Transaction txn, Habit habit) async {
    final batch = txn.batch()
      ..insert('habits', {
        'id': habit.id,
        'name': habit.name,
        'reminder_minutes': habit.reminderMinutes,
      });
    for (final phase in habit.phases) {
      batch.insert('phases', {
        'habit_id': habit.id,
        'start_day': phase.start.number,
        'end_day': phase.end?.number,
        'schedule': phase.schedule.code,
      });
    }
    for (final MapEntry(key: day, value: mark) in habit.marks.entries) {
      batch.insert('marks', _markRow(habit.id, day, mark));
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> saveMark(int habitId, Day day, Mark? mark) => mark == null
      ? _db.delete('marks', where: 'habit_id = ? AND day = ?', whereArgs: [habitId, day.number])
      : _db.insert('marks', _markRow(habitId, day, mark),
          conflictAlgorithm: ConflictAlgorithm.replace);

  Map<String, Object?> _markRow(int habitId, Day day, Mark mark) =>
      {'habit_id': habitId, 'day': day.number, 'mark': mark.name};

  @override
  Future<void> delete(int habitId) => _db.delete('habits', where: 'id = ?', whereArgs: [habitId]);

  @override
  Future<String?> readSetting(String key) async {
    final rows = await _db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.single['value'] as String;
  }

  @override
  Future<void> writeSetting(String key, String value) =>
      _db.insert('settings', {'key': key, 'value': value},
          conflictAlgorithm: ConflictAlgorithm.replace);
}
