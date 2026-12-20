import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app.dart';
import 'package:habit_tracker/models/alert_style.dart';
import 'package:habit_tracker/models/mark.dart';
import 'package:habit_tracker/models/schedule.dart';
import 'package:habit_tracker/services/alert_choice.dart';
import 'package:habit_tracker/services/habit_book.dart';
import 'package:habit_tracker/services/reminder_service.dart';
import 'package:habit_tracker/services/theme_choice.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';
import 'support/memory_store.dart';
import 'support/samples.dart';

/// Set SHOTS to a folder to save a picture of each screen.
final shots = Platform.environment['SHOTS'];

void main() {
  late MemoryStore store;
  late HabitBook book;
  late FakeNotifier notifier;
  late FakeBackupFiles files;

  Future<void> loadFonts() async {
    final fonts = Directory(
        '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts');
    for (final (family, files) in [
      ('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']),
      ('MaterialIcons', ['MaterialIcons-Regular.otf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final path = File('${fonts.path}/$file');
        loader.addFont(path.readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  }

  setUpAll(loadFonts);

  Future<void> pumpApp(
    WidgetTester tester, {
    bool isEmpty = false,
    Size size = const Size(390, 844),
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    store = MemoryStore(isEmpty ? const [] : sampleHabits());
    book = HabitBook(store, clock: () => sunday);
    final theme = ThemeChoice(store)..value = mode;
    await book.load();
    notifier = FakeNotifier();
    files = FakeBackupFiles();
    final alert = AlertChoice(store);
    final services = AppServices(
      book: book,
      theme: theme,
      alert: alert,
      reminders: ReminderService(book, alert, notifier),
      files: files,
    );
    await tester.pumpWidget(RepaintBoundary(child: HabitTrackerApp(services: services)));
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/logo.png'), tester.element(find.byType(MaterialApp))));
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    if (shots == null) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('a habit can be marked today', (tester) async {
    await pumpApp(tester);
    expect(find.text('0 of 4 logged'), findsOneWidget);
    await tapOn(tester, find.byTooltip('Done: Read 20 minutes'));
    await tapOn(tester, find.byTooltip('Partial: Meditate'));
    await tapOn(tester, find.byTooltip('Missed: Water the plants'));
    expect(find.text('3 of 4 logged'), findsOneWidget);
    expect(store.habits[1]!.marks[sunday], Mark.done);
    expect(store.habits[2]!.marks[sunday], Mark.partial);
    await shoot(tester, 'today_light');
    await tapOn(tester, find.byTooltip('Done: Read 20 minutes'));
    expect(store.habits[1]!.marks[sunday], isNull);
  });

  testWidgets('a weekly habit has no missed button', (tester) async {
    await pumpApp(tester);
    expect(find.byTooltip('Missed: Run'), findsNothing);
    expect(find.byTooltip('Done: Run'), findsOneWidget);
  });

  testWidgets('yesterday can be filled in from the prompt', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Fill in'));
    expect(find.text('Missed, no entry'), findsWidgets);
    await tapOn(tester, find.byTooltip('Done: Meditate'));
    expect(store.habits[2]!.marks[sunday - 1], Mark.done);
  });

  testWidgets('the theme switch is remembered', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Switch to dark theme'));
    expect(store.settings['theme'], 'dark');
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    await shoot(tester, 'today_dark');
  });

  testWidgets('the reminder sound is chosen and remembered', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Reminder sound'));
    await shoot(tester, 'reminder_sound');
    await tapOn(tester, find.text('Alarm'));
    expect(store.settings['alert'], AlertStyle.alarm.name);
    expect(
        tester.widget<RadioGroup<AlertStyle>>(find.byType(RadioGroup<AlertStyle>)).groupValue,
        AlertStyle.alarm);
  });

  testWidgets('a habit is added from empty', (tester) async {
    await pumpApp(tester, isEmpty: true);
    await shoot(tester, 'empty');
    await tapOn(tester, find.text('Add your first habit'));
    await tapOn(tester, find.widgetWithText(FilledButton, 'Add habit'));
    expect(find.text('Give the habit a name.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Walk');
    await tapOn(tester, find.text('Times a week'));
    await tapOn(tester, find.byTooltip('More'));
    await tapOn(tester, find.text('66 days'));
    expect(find.text('Give the habit a name.'), findsNothing);
    await shoot(tester, 'form');
    await tapOn(tester, find.widgetWithText(FilledButton, 'Add habit'));
    final added = store.habits.values.single;
    expect(added.current.schedule, const TimesPerWeek(4));
    expect(added.current.end, sunday + 65);
    expect(find.text('Walk'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.habits, isEmpty);
  });

  testWidgets('reports show both figures and lead to an ended habit', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Reports'));
    final score = book.scores.ofAll(book.habits, from: sunday - 30);
    expect(find.text('${score.followed} of ${score.expected}', findRichText: true), findsOneWidget);
    await shoot(tester, 'reports_light');
    await tester.scrollUntilVisible(find.text('No sugar'), 200,
        scrollable: find.descendant(
            of: find.byType(ListView).hitTestable(), matching: find.byType(Scrollable)).first);
    await shoot(tester, 'reports_bottom');
    await tapOn(tester, find.text('No sugar'));
    await tester.scrollUntilVisible(find.text('Resume for 30 days'), 200,
        scrollable: find.byType(Scrollable).first);
    await tapOn(tester, find.text('Resume for 30 days'));
    expect(store.habits[6]!.phases.length, 2);
    expect(store.habits[6]!.current.end, sunday + 29);
  });

  testWidgets('deleting asks first and can be undone', (tester) async {
    await pumpApp(tester, mode: ThemeMode.dark);
    await tapOn(tester, find.text('Meditate'));
    await shoot(tester, 'detail_dark');
    await tapOn(tester, find.text('Edit'));
    await tapOn(tester, find.text('Delete habit'));
    await tapOn(tester, find.text('Keep it'));
    expect(store.habits.length, 6);
    await tapOn(tester, find.text('Delete habit'));
    await tapOn(tester, find.text('Delete'));
    expect(store.habits.length, 5);
    expect(find.text('Meditate'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.habits[2]!.marks, isNotEmpty);
  });

  testWidgets('turning a reminder on warns when notifications are blocked', (tester) async {
    await pumpApp(tester, isEmpty: true);
    notifier.isAllowed = false;
    await tapOn(tester, find.byTooltip('Add habit'));
    await tapOn(tester, find.text('On'));
    expect(find.text('20:00'), findsOneWidget);
    expect(find.textContaining('Notifications are off'), findsOneWidget);
    await tapOn(tester, find.text('Off'));
    expect(find.textContaining('Notifications are off'), findsNothing);
  });

  testWidgets('a backup can be saved, restored and undone', (tester) async {
    await pumpApp(tester);
    await tapOn(tester, find.text('Reports'));
    await tapOn(tester, find.byTooltip('Backup'));
    await shoot(tester, 'backup');
    await tapOn(tester, find.text('Save a backup'));
    expect(find.text('Backup saved'), findsOneWidget);
    await book.remove(book.find(1)!);
    await tapOn(tester, find.text('Choose a backup file'));
    expect(find.textContaining('5 habits on this phone'), findsOneWidget);
    await tapOn(tester, find.text('Replace'));
    expect(store.habits.length, 6);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.habits.length, 5);
    files.content = 'nonsense';
    await tapOn(tester, find.text('Choose a backup file'));
    expect(find.text('This isn’t a habit backup file.'), findsOneWidget);
    expect(store.habits.length, 5);
  });

  testWidgets('screens fit a small phone with large text', (tester) async {
    await pumpApp(tester, size: const Size(320, 568), textScale: 1.5);
    await shoot(tester, 'small_today');
    await tapOn(tester, find.byTooltip('Reminder sound'));
    await shoot(tester, 'small_reminder_sound');
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.byTooltip('Buy me a coffee'));
    expect(find.text('kaeswar@okicici'), findsOneWidget);
    await shoot(tester, 'small_donate');
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.text('Reports'));
    await shoot(tester, 'small_reports');
    await tapOn(tester, find.text('Today').first);
    await tapOn(tester, find.byTooltip('Add habit'));
    await tapOn(tester, find.text('Set weekdays'));
    expect(tester.takeException(), isNull);
  });
}
