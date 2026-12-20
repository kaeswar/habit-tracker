import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/day.dart';
import '../models/habit.dart';
import '../models/mark.dart';
import '../services/habit_book.dart';
import 'day_format.dart';
import 'donate_screen.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';
import 'reminder_sound_screen.dart';
import 'widgets/mark_buttons.dart';
import 'widgets/progress_bar.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  bool _showYesterday = false;

  @override
  Widget build(BuildContext context) {
    final book = AppScope.bookOf(context);
    final text = Theme.of(context).textTheme;
    final day = _showYesterday ? book.yesterday : book.today;
    final due = book.habits.where((habit) => habit.targetOn(day) != null).toList();
    final logged = due.where((habit) => habit.marks.containsKey(day)).length;
    final forgotten = _showYesterday ? const <Habit>[] : _forgottenYesterday(book);
    final notDue = [
      for (final habit in book.habits)
        if (habit.targetOn(day) == null)
          if (habit.nextDueAfter(day) case final next?) (habit, next),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        _header(context, day),
        const SizedBox(height: 16),
        SegmentedButton(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('Yesterday')),
            ButtonSegment(value: false, label: Text('Today')),
          ],
          selected: {_showYesterday},
          onSelectionChanged: (choice) => setState(() => _showYesterday = choice.single),
        ),
        if (due.isEmpty)
          _emptyMessage(context, book)
        else
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Row(
              spacing: 12,
              children: [
                Expanded(child: ProgressBar(logged / due.length)),
                Text('$logged of ${due.length} logged', style: text.bodyMedium),
              ],
            ),
          ),
        for (final habit in due) ...[_HabitRow(habit: habit, day: day), const Divider()],
        if (forgotten.isNotEmpty) _fillInYesterday(context, forgotten),
        if (notDue.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('Not due', style: text.titleMedium),
          for (final (habit, next) in notDue) _notDueRow(context, habit, next),
        ],
      ],
    );
  }

  List<Habit> _forgottenYesterday(HabitBook book) => book.habits.where((habit) {
        final target = habit.targetOn(book.yesterday);
        return target != null && !target.isWeekly && !habit.marks.containsKey(book.yesterday);
      }).toList();

  Widget _header(BuildContext context, Day day) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 8,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset('assets/logo.png', width: 28, height: 28, excludeFromSemantics: true),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(HabitTrackerApp.name,
                    style: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.primary)),
              ),
            ),
            IconButton(
              tooltip: 'Buy me a coffee',
              icon: const Icon(Icons.coffee_outlined),
              onPressed: () => DonateScreen.open(context),
            ),
            IconButton(
              tooltip: 'Reminder sound',
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => ReminderSoundScreen.open(context),
            ),
            IconButton(
              tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
              icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              onPressed: () =>
                  AppScope.of(context).theme.choose(isDark ? ThemeMode.light : ThemeMode.dark),
            ),
            IconButton.filled(
              tooltip: 'Add habit',
              icon: const Icon(Icons.add_rounded),
              onPressed: () => HabitFormScreen.open(context),
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(_showYesterday ? 'Yesterday' : 'Today', style: theme.textTheme.headlineMedium),
        Text(day.long, style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Widget _emptyMessage(BuildContext context, HabitBook book) {
    final text = Theme.of(context).textTheme;
    if (book.habits.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Text('Nothing due ${_showYesterday ? 'yesterday' : 'today'}.',
            textAlign: TextAlign.center, style: text.bodyMedium),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        spacing: 16,
        children: [
          Text('No habits yet', style: text.titleMedium),
          FilledButton(
            onPressed: () => HabitFormScreen.open(context),
            child: const Text('Add your first habit'),
          ),
        ],
      ),
    );
  }

  Widget _fillInYesterday(BuildContext context, List<Habit> habits) {
    final theme = Theme.of(context);
    final names = habits.map((habit) => habit.name).join(', ');
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Material(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _showYesterday = true),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text('No entry yesterday: $names', style: theme.textTheme.bodyLarge),
                ),
                Text('Fill in',
                    style: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _notDueRow(BuildContext context, Habit habit, Day next) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => HabitDetailScreen.open(context, habit),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          spacing: 12,
          children: [
            Expanded(child: Text(habit.name, style: text.bodyLarge)),
            Text('Next ${next.shortWithWeekday}', style: text.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  final Habit habit;
  final Day day;

  const _HabitRow({required this.habit, required this.day});

  @override
  Widget build(BuildContext context) {
    final book = AppScope.bookOf(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: InkWell(
              onTap: () => HabitDetailScreen.open(context, habit),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: text.titleMedium),
                    Text(_status(book.today), style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
          MarkButtons(
            habitName: habit.name,
            selected: habit.marks[day],
            canMiss: !habit.targetOn(day)!.isWeekly,
            onPressed: (mark) => book.toggleMark(habit.id, day, mark),
          ),
        ],
      ),
    );
  }

  String _status(Day today) {
    final target = habit.targetOn(day)!;
    if (target.isWeekly) {
      if (target.goal == 0) return 'Counts from Monday';
      final points = habit.pointsIn(target);
      final shown = points % 1 == 0 ? points.toInt() : points;
      return '$shown of ${target.goal} this week';
    }
    return switch (habit.marks[day]) {
      Mark.done => 'Done',
      Mark.partial => 'Partial',
      Mark.missed => 'Missed',
      null when day < today => 'Missed, no entry',
      null => habit.current.schedule.label,
    };
  }
}
