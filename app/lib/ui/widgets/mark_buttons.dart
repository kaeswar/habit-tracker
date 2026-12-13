import 'package:material_ui/material_ui.dart';

import '../../models/mark.dart';

class MarkButtons extends StatelessWidget {
  final String habitName;
  final Mark? selected;
  final bool canMiss;
  final ValueChanged<Mark> onPressed;

  const MarkButtons({
    super.key,
    required this.habitName,
    required this.selected,
    required this.canMiss,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(context, Mark.done, 'Done', Icons.check_rounded),
          _button(context, Mark.partial, 'Partial', Icons.contrast_rounded),
          canMiss
              ? _button(context, Mark.missed, 'Missed', Icons.close_rounded)
              : const SizedBox(width: 48),
        ],
      );

  Widget _button(BuildContext context, Mark mark, String label, IconData icon) {
    final colors = Theme.of(context).colorScheme;
    final isOn = selected == mark;
    final (fill, ink, edge) = switch (mark) {
      _ when !isOn => (Colors.transparent, colors.onSurfaceVariant, colors.outlineVariant),
      Mark.done => (colors.primary, colors.onPrimary, colors.primary),
      Mark.partial => (colors.primaryContainer, colors.onPrimaryContainer, colors.primary),
      Mark.missed => (Colors.transparent, colors.error, colors.error),
    };
    return Semantics(
      selected: isOn,
      child: IconButton(
        tooltip: '$label: $habitName',
        onPressed: () => onPressed(mark),
        icon: Icon(icon, size: 22),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(42),
          minimumSize: const Size.square(42),
          backgroundColor: fill,
          foregroundColor: ink,
          side: BorderSide(color: edge, width: isOn ? 2 : 1.5),
        ),
      ),
    );
  }
}
