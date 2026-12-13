import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/day.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/models/habit_draft.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/models/schedule.dart';
import 'package:habit_tracker/services/habit_book.dart';
import 'package:habit_tracker/storage/sqlite_habit_store.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/samples.dart';

void main() {
  late Directory dir;
  late SqliteHabitStore store;
  late Day today;

  Future<SqliteHabitStore> open() =>
      SqliteHabitStore.open(databaseFactoryFfi, p.join(dir.path, 'habits.db'));

  Future<HabitBook> reopen() async {
    await store.close();
    store = await open();
    final book = HabitBook(store, clock: () => today);
    await book.load();
    return book;
  }

  HabitDraft draft({String name = 'Read', Schedule schedule = const Daily(), Day? end}) =>
      HabitDraft(name: name, schedule: schedule, start: today, end: end, reminderMinutes: 390);

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    today = Day.of(DateTime(2026, 12, 7));
    dir = await Directory.systemTemp.createTemp('habit_store');
    store = await open();
  });

  tearDown(() async {
    await store.close();
    await dir.delete(recursive: true);
  });

  test('habits, phases and marks survive a restart', () async {
    var book = await reopen();
    final habit = await book.add(draft(end: today + 20));
    await book.toggleMark(habit.id, today, Mark.partial);
    today += 1;
    await book.toggleMark(habit.id, today, Mark.done);
    await book.revise(book.find(habit.id)!, draft(name: 'Read more', schedule: Weekdays([2, 4])));

    book = await reopen();
    final saved = book.habits.single;
    expect((saved.name, saved.reminderMinutes), ('Read more', 390));
    expect(saved.phases.map((phase) => phase.schedule.code), ['daily', 'weekdays:2,4']);
    expect(saved.phases.map((phase) => phase.end), [today - 1, null]);
    expect(saved.marks, {today - 1: Mark.partial, today: Mark.done});
  });

  test('tapping the same mark twice clears it', () async {
    var book = await reopen();
    final habit = await book.add(draft());
    await book.toggleMark(habit.id, today, Mark.done);
    await book.toggleMark(habit.id, today, Mark.done);
    book = await reopen();
    expect(book.habits.single.marks, isEmpty);
  });

  test('only today and yesterday can be marked', () async {
    final book = await reopen();
    final Habit(:id) = await book.add(draft());
    final start = today;
    today += 2;
    await book.toggleMark(id, start, Mark.done);
    await book.toggleMark(id, today + 1, Mark.done);
    expect(book.find(id)!.marks, isEmpty);
    await book.toggleMark(id, today - 1, Mark.done);
    expect(book.find(id)!.marks, {today - 1: Mark.done});
  });

  test('a deleted habit takes its history with it and can be restored', () async {
    var book = await reopen();
    final Habit(:id) = await book.add(draft());
    await book.toggleMark(id, today, Mark.done);
    final habit = book.find(id)!;
    await book.remove(habit);
    book = await reopen();
    expect(book.habits, isEmpty);
    await book.restore(habit);
    book = await reopen();
    expect(book.habits.single.marks, {today: Mark.done});
  });

  test('undoing an edit keeps marks made since', () async {
    final book = await reopen();
    final before = await book.add(draft());
    await book.revise(before, draft(name: 'Renamed'));
    await book.toggleMark(before.id, today, Mark.done);
    await book.restore(before);
    expect(book.habits.single.name, 'Read');
    expect(book.habits.single.marks, {today: Mark.done});
  });

  test('replacing everything survives a restart', () async {
    var book = await reopen();
    await book.add(draft(name: 'Old'));
    await book.replaceAll(sampleHabits());
    book = await reopen();
    expect(book.habits.map((habit) => habit.name), sampleHabits().map((habit) => habit.name));
    expect(book.habits.first.marks, sampleHabits().first.marks);
  });

  test('settings are saved', () async {
    expect(await store.readSetting('theme'), isNull);
    await store.writeSetting('theme', 'dark');
    await store.writeSetting('theme', 'light');
    expect(await store.readSetting('theme'), 'light');
  });
}
