import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/habit.dart';
import '../services/habit_book.dart';
import 'day_format.dart';
import 'habit_form_screen.dart';
import 'undo_snack.dart';
import 'widgets/month_calendar.dart';
import 'widgets/score_summary.dart';

class HabitDetailScreen extends StatelessWidget {
  static const _extension = 30;

  final int habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  static Future<void> open(BuildContext context, Habit habit) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habit.id)),
      );

  @override
  Widget build(BuildContext context) {
    final book = AppScope.bookOf(context);
    final habit = book.find(habitId);
    if (habit == null) return const Scaffold();

    final text = Theme.of(context).textTheme;
    final hasEnded = habit.hasEnded(book.today);
    final end = habit.current.end;
    final reminder = habit.reminderMinutes;
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => HabitFormScreen.open(context, habit),
            child: const Text('Edit'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(habit.name, style: text.headlineMedium),
            Text(habit.current.schedule.label, style: text.bodyMedium),
            const SizedBox(height: 22),
            ScoreSummary(score: book.scores.of(habit), unit: habit.unit),
            const SizedBox(height: 16),
            MonthCalendar(habit: habit, today: book.today),
            const SizedBox(height: 20),
            _fact(text, 'Start', habit.start.full),
            _fact(text, hasEnded ? 'Ended' : 'End', end?.full ?? 'No end date'),
            _fact(text, 'Reminder', reminder == null ? 'Off' : formatMinutes(reminder)),
            if (end != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _extend(ScaffoldMessenger.of(context), book, habit),
                child: Text(hasEnded ? 'Resume for $_extension days' : 'Extend by $_extension days'),
              ),
            ],
            if (hasEnded)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Starts again today. The days since ${end!.short} won’t count as missed.',
                  style: text.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _extend(ScaffoldMessengerState messenger, HabitBook book, Habit habit) async {
    await book.extend(habit, _extension);
    final end = book.find(habit.id)!.current.end!;
    messenger.showUndo('Now ends ${end.full}', () => book.restore(habit));
  }

  Widget _fact(TextTheme text, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: text.bodyMedium)),
            Text(value, style: text.bodyLarge),
          ],
        ),
      );
}
