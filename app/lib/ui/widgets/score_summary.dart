import 'package:material_ui/material_ui.dart';

import '../../models/mark.dart';
import '../../models/score.dart';
import 'mark_tile.dart';

class ScoreSummary extends StatelessWidget {
  final Score score;
  final String unit;

  const ScoreSummary({super.key, required this.score, required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = TextSpan(
      text: ' of ${score.expected}',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 28,
          runSpacing: 16,
          children: [
            _figure(theme, TextSpan(text: score.percent), 'Consistency'),
            _figure(theme, TextSpan(text: '${score.followed}', children: [total]), '$unit followed'),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            _count(Mark.done, '${score.done} done'),
            _count(Mark.partial, '${score.partial} partial'),
            _count(Mark.missed, '${score.missed} missed'),
          ],
        ),
      ],
    );
  }

  Widget _figure(ThemeData theme, TextSpan number, String caption) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(number, style: theme.textTheme.displaySmall),
          const SizedBox(height: 6),
          Text(caption, style: theme.textTheme.bodyMedium),
        ],
      );

  Widget _count(Mark mark, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          SizedBox.square(dimension: 14, child: MarkTile(mark: mark, radius: 4)),
          Text(label),
        ],
      );
}
