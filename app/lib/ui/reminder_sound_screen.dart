import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/alert_style.dart';
import '../services/alert_choice.dart';

class ReminderSoundScreen extends StatelessWidget {
  final AlertChoice alert;

  const ReminderSoundScreen({super.key, required this.alert});

  static Future<void> open(BuildContext context) {
    final alert = AppScope.of(context).alert;
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReminderSoundScreen(alert: alert)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text('Reminder sound', style: text.headlineMedium),
            const SizedBox(height: 12),
            Text('Used for the reminders of all your habits.', style: text.bodyLarge),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: alert,
              builder: (context, style, _) => RadioGroup<AlertStyle>(
                groupValue: style,
                onChanged: (choice) => alert.choose(choice!),
                child: Column(
                  children: [
                    _option(AlertStyle.standard, 'Standard',
                        'A 5-second tone with vibration. Quiet when your phone is on silent.'),
                    _option(AlertStyle.alarm, 'Alarm',
                        'Rings for up to 1 minute or until you dismiss it. Uses the alarm volume, even on silent.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(AlertStyle style, String title, String detail) => RadioListTile(
        value: style,
        title: Text(title),
        subtitle: Text(detail),
        contentPadding: EdgeInsets.zero,
      );
}
