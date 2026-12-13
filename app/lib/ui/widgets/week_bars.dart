import 'package:material_ui/material_ui.dart';

import '../../models/day.dart';
import '../../models/score.dart';
import '../day_format.dart';

class WeekBars extends StatelessWidget {
  static const _height = 96.0;

  final List<(Day, Score)> weeks;

  const WeekBars(this.weeks, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        spacing: 10,
        children: [
          for (final (start, score) in weeks)
            Expanded(child: _bar(Theme.of(context), start, score, start == weeks.last.$1)),
        ],
      );

  Widget _bar(ThemeData theme, Day start, Score score, bool isLatest) => Column(
        spacing: 4,
        children: [
          FittedBox(
            child: Text(score.percent, style: theme.textTheme.titleMedium!.copyWith(fontSize: 13)),
          ),
          Container(
            height: _height,
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 2 + (_height - 2) * score.ratio,
              decoration: BoxDecoration(
                color: isLatest ? theme.colorScheme.primary : theme.colorScheme.primaryContainer,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ),
          ),
          Text('${start.date.day}\n${start.shortMonth}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(fontSize: 13, height: 1.35)),
        ],
      );
}
