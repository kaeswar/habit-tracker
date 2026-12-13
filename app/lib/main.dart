import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'app.dart';
import 'services/alert_choice.dart';
import 'services/habit_book.dart';
import 'services/phone_notifier.dart';
import 'services/reminder_service.dart';
import 'services/theme_choice.dart';
import 'storage/backup_files.dart';
import 'storage/sqlite_habit_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final path = p.join(await getDatabasesPath(), 'habits.db');
  final store = await SqliteHabitStore.open(databaseFactory, path);
  final book = HabitBook(store);
  final theme = ThemeChoice(store);
  final alert = AlertChoice(store);
  await Future.wait([book.load(), theme.load(), alert.load()]);
  final reminders = ReminderService(book, alert, PhoneNotifier());
  runApp(HabitTrackerApp(
    services: AppServices(
      book: book,
      theme: theme,
      alert: alert,
      reminders: reminders,
      files: const PhoneBackupFiles(),
    ),
  ));
  await reminders.start();
}
