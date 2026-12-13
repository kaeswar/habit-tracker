import 'package:material_ui/material_ui.dart';

import '../../models/day.dart';
import '../../models/habit.dart';
import '../../models/mark.dart';
import '../../models/schedule.dart';
import '../day_format.dart';
import 'mark_tile.dart';

class MonthCalendar extends StatefulWidget {
  final Habit habit;
  final Day today;

  const MonthCalendar({super.key, required this.habit, required this.today});

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  int _offset = 0;

  Day _monthStart(int offset) {
    final today = widget.today.date;
    return Day.of(DateTime.utc(today.year, today.month + offset));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = _monthStart(_offset);
    final last = _monthStart(_offset + 1) - 1;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: first > widget.habit.start ? () => setState(() => _offset--) : null,
            ),
            Expanded(
              child: Text('${first.monthName} ${first.date.year}',
                  textAlign: TextAlign.center, style: text.titleMedium),
            ),
            IconButton(
              tooltip: 'Next month',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: last < widget.today ? () => setState(() => _offset++) : null,
            ),
          ],
        ),
        Row(
          children: [
            for (final name in Weekdays.names)
              Expanded(
                child: Text(name,
                    textAlign: TextAlign.center, style: text.bodyMedium!.copyWith(fontSize: 13)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var blank = 1; blank < first.weekday; blank++) const SizedBox(),
            for (var day = first; day <= last; day += 1) _dayTile(day),
          ],
        ),
      ],
    );
  }

  Widget _dayTile(Day day) {
    final target = day <= widget.today ? widget.habit.targetOn(day) : null;
    final logged = target == null ? null : widget.habit.marks[day];
    final isBlank = target != null && logged == null;
    final isPending = isBlank && day == widget.today;
    final mark = isBlank && !isPending && !target.isWeekly ? Mark.missed : logged;
    final state = isPending ? 'pending' : mark?.name;
    return Semantics(
      label: state == null ? day.short : '${day.short}, $state',
      excludeSemantics: true,
      child: MarkTile(mark: mark, isPending: isPending, label: '${day.date.day}'),
    );
  }
}
