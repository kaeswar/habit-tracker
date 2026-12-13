import 'package:material_ui/material_ui.dart';

import '../../models/mark.dart';

class MarkTile extends StatelessWidget {
  final Mark? mark;
  final bool isPending;
  final double radius;
  final String label;

  const MarkTile({super.key, this.mark, this.isPending = false, this.radius = 9, this.label = ''});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (ink, edge) = switch (mark) {
      Mark.done => (colors.onPrimary, colors.primary),
      Mark.partial => (colors.onSurface, colors.primary),
      Mark.missed => (colors.error, colors.error),
      null when isPending => (colors.onSurface, colors.onSurfaceVariant),
      null => (colors.onSurfaceVariant, Colors.transparent),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: edge, width: 1.5),
        color: mark == Mark.done ? colors.primary : null,
        gradient: mark == Mark.partial
            ? LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                stops: const [0.5, 0.5],
                colors: [colors.primaryContainer, colors.primaryContainer.withAlpha(0)],
              )
            : null,
      ),
      child: label.isEmpty
          ? null
          : Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: ink,
                  fontWeight: mark == Mark.done ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
    );
  }
}
