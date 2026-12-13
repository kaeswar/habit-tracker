import '../models/alert_style.dart';
import '../models/reminder.dart';
import 'alert_choice.dart';
import 'habit_book.dart';
import 'reminder_planner.dart';

abstract interface class Notifier {
  Future<bool> requestPermission();
  Future<void> schedule(Reminder reminder, AlertStyle style);
  Future<void> cancel(int id);
  Future<void> cancelAll();
}

/// Keeps the phone's scheduled notifications in step with the habits and the chosen alert.
class ReminderService {
  final HabitBook _book;
  final AlertChoice _alert;
  final Notifier _notifier;
  final DateTime Function() _clock;
  final _scheduled = <int, (Reminder, AlertStyle)>{};
  bool _isSyncing = false;
  bool _isStale = false;

  ReminderService(this._book, this._alert, this._notifier, {this._clock = DateTime.now});

  Future<bool> requestPermission() => _notifier.requestPermission();

  Future<void> start() async {
    await _notifier.cancelAll();
    _book.addListener(sync);
    _alert.addListener(sync);
    await sync();
  }

  Future<void> sync() async {
    _isStale = true;
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      while (_isStale) {
        _isStale = false;
        await _apply(const ReminderPlanner().plan(_book.habits, _clock()));
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _apply(List<Reminder> plan) async {
    final style = _alert.value;
    final wanted = {for (final reminder in plan) reminder.id: reminder};
    for (final id in _scheduled.keys.toList()) {
      if (wanted.containsKey(id)) continue;
      await _notifier.cancel(id);
      _scheduled.remove(id);
    }
    for (final reminder in plan) {
      if (_scheduled[reminder.id] case (final existing, final existingStyle)
          when existing.title == reminder.title &&
              existing.body == reminder.body &&
              existingStyle == style) {
        continue;
      }
      await _notifier.schedule(reminder, style);
      _scheduled[reminder.id] = (reminder, style);
    }
  }
}
