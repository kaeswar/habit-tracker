import 'package:habit_tracker/models/alert_style.dart';
import 'package:habit_tracker/models/reminder.dart';
import 'package:habit_tracker/services/reminder_service.dart';
import 'package:habit_tracker/storage/backup_files.dart';

class FakeNotifier implements Notifier {
  final scheduled = <int, Reminder>{};
  final styles = <int, AlertStyle>{};
  bool isAllowed = true;
  int scheduleCalls = 0;

  List<String> get summary => [
        for (final reminder in scheduled.values.toList()..sort((a, b) => a.id.compareTo(b.id)))
          '${reminder.time.day} ${reminder.time.hour}:${reminder.time.minute} ${reminder.habitNames.join('+')}',
      ];

  @override
  Future<bool> requestPermission() async => isAllowed;

  @override
  Future<void> schedule(Reminder reminder, AlertStyle style) async {
    scheduleCalls++;
    scheduled[reminder.id] = reminder;
    styles[reminder.id] = style;
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  @override
  Future<void> cancelAll() async => scheduled.clear();
}

class FakeBackupFiles implements BackupFiles {
  String? content;

  @override
  Future<bool> save(String name, String text) async {
    content = text;
    return true;
  }

  @override
  Future<String?> open() async => content;
}
