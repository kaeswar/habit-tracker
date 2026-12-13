import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/day.dart';
import '../models/habit.dart';
import '../models/score.dart';
import '../services/habit_book.dart';
import 'backup_screen.dart';
import 'day_format.dart';
import 'habit_detail_screen.dart';
import 'widgets/progress_bar.dart';
import 'widgets/score_summary.dart';
import 'widgets/week_bars.dart';

enum ReportRange {
  week('7 days', 7),
  month('30 days', 30),
  all('All', null);

  final String label;
  final int? days;

  const ReportRange(this.label, this.days);

  Day? startFrom(Day today) => days == null ? null : today - days!;
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const _weekCount = 6;

  ReportRange _range = ReportRange.month;

  @override
  Widget build(BuildContext context) {
    final book = AppScope.bookOf(context);
    final text = Theme.of(context).textTheme;
    final from = _range.startFrom(book.today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Row(
          children: [
            Expanded(child: Text('Reports', style: text.headlineMedium)),
            IconButton(
              tooltip: 'Backup',
              icon: const Icon(Icons.settings_backup_restore_rounded),
              onPressed: () => BackupScreen.open(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SegmentedButton(
          showSelectedIcon: false,
          segments: [
            for (final range in ReportRange.values)
              ButtonSegment(value: range, label: Text(range.label)),
          ],
          selected: {_range},
          onSelectionChanged: (choice) => setState(() => _range = choice.single),
        ),
        const SizedBox(height: 24),
        ScoreSummary(score: book.scores.ofAll(book.habits, from: from), unit: 'Check-ins'),
        const SizedBox(height: 28),
        Text('Last $_weekCount full weeks', style: text.titleMedium),
        const SizedBox(height: 10),
        WeekBars(_recentWeeks(book)),
        const SizedBox(height: 28),
        Text('By habit', style: text.titleMedium),
        if (book.habits.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('Your habits will show here.', style: text.bodyMedium),
          ),
        for (final habit in book.habits)
          _HabitReportRow(
            habit: habit,
            score: book.scores.of(habit, from: from),
            hasEnded: habit.hasEnded(book.today),
          ),
      ],
    );
  }

  List<(Day, Score)> _recentWeeks(HabitBook book) => [
        for (var back = _weekCount; back > 0; back--)
          _weekScore(book, book.today.monday - 7 * back),
      ];

  (Day, Score) _weekScore(HabitBook book, Day start) =>
      (start, book.scores.ofAll(book.habits, from: start, to: start + 6));
}

class _HabitReportRow extends StatelessWidget {
  final Habit habit;
  final Score score;
  final bool hasEnded;

  const _HabitReportRow({required this.habit, required this.score, required this.hasEnded});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final status = hasEnded ? 'Ended ${habit.current.end!.short}' : habit.current.schedule.label;
    final count = score.isEmpty
        ? 'No results yet'
        : '${score.followed} of ${score.expected} ${habit.unit.toLowerCase()}';
    return InkWell(
      onTap: () => HabitDetailScreen.open(context, habit),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            _line(habit.name, score.percent, text.titleMedium!),
            _line(status, count, text.bodyMedium!),
            const SizedBox(height: 8),
            ProgressBar(score.ratio),
          ],
        ),
      ),
    );
  }

  Widget _line(String left, String right, TextStyle style) => Row(
        spacing: 12,
        children: [Expanded(child: Text(left, style: style)), Text(right, style: style)],
      );
}
