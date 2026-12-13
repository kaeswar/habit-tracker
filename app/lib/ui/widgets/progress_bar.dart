import 'package:material_ui/material_ui.dart';

class ProgressBar extends StatelessWidget {
  final double value;

  const ProgressBar(this.value, {super.key});

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
        value: value,
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        backgroundColor: Theme.of(context).colorScheme.outlineVariant,
      );
}
