import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/day.dart';
import '../models/habit.dart';
import '../services/backup_codec.dart';
import 'undo_snack.dart';

class BackupScreen extends StatefulWidget {
  final AppServices services;

  const BackupScreen({super.key, required this.services});

  static Future<void> open(BuildContext context) {
    final services = AppScope.of(context);
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BackupScreen(services: services)),
    );
  }

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  static const _codec = BackupCodec();

  bool _isBusy = false;

  AppServices get _services => widget.services;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasHabits = AppScope.bookOf(context).habits.isNotEmpty;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text('Backup', style: text.headlineMedium),
            const SizedBox(height: 12),
            Text(
              'Your habits are stored only on this phone. Save a backup somewhere else, '
              'such as Google Drive, so you don’t lose them with the phone.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isBusy || !hasHabits ? null : () => _run(_save),
              child: const Text('Save a backup'),
            ),
            const SizedBox(height: 32),
            Text('Restore', style: text.titleMedium),
            const SizedBox(height: 4),
            Text('Replaces the habits on this phone with the ones in a backup file.',
                style: text.bodyLarge),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _isBusy ? null : () => _run(_restore),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Choose a backup file'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    try {
      await action();
    } on FormatException catch (error) {
      messenger.showMessage(error.message);
    } on PlatformException {
      messenger.showMessage('The file couldn’t be opened or saved.');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final date = Day.today().date.toIso8601String().substring(0, 10);
    final isSaved = await _services.files
        .save('habits-$date.json', _codec.encode(_services.book.habits));
    if (isSaved) messenger.showMessage('Backup saved');
  }

  Future<void> _restore() async {
    final messenger = ScaffoldMessenger.of(context);
    final text = await _services.files.open();
    if (text == null) return;
    final restored = _codec.decode(text);
    final previous = _services.book.habits;
    if (previous.isNotEmpty && !await _confirm(previous, restored)) return;
    await _services.book.replaceAll(restored);
    messenger.showUndo(
      'Restored ${_count(restored)}',
      () => _services.book.replaceAll(previous),
    );
  }

  Future<bool> _confirm(List<Habit> previous, List<Habit> restored) async {
    if (!mounted) return false;
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace your habits?'),
        content: Text('The ${_count(previous)} on this phone and their history will be replaced '
            'by ${_count(restored)} from the backup.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Replace')),
        ],
      ),
    );
    return isConfirmed ?? false;
  }

  String _count(List<Habit> habits) => habits.length == 1 ? '1 habit' : '${habits.length} habits';
}
