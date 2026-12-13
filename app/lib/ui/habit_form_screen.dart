import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/day.dart';
import '../models/habit.dart';
import '../models/habit_draft.dart';
import '../models/schedule.dart';
import '../services/habit_book.dart';
import 'day_format.dart';
import 'undo_snack.dart';

enum SchedulePattern {
  daily('Every day'),
  weekdays('Set weekdays'),
  everyNDays('Every few days'),
  timesPerWeek('Times a week');

  final String label;

  const SchedulePattern(this.label);

  static SchedulePattern of(Schedule schedule) => switch (schedule) {
        Daily() => daily,
        Weekdays() => weekdays,
        EveryNDays() => everyNDays,
        TimesPerWeek() => timesPerWeek,
      };
}

class HabitFormScreen extends StatefulWidget {
  final AppServices services;
  final Habit? habit;

  const HabitFormScreen({super.key, required this.services, this.habit});

  static Future<void> open(BuildContext context, [Habit? habit]) {
    final services = AppScope.of(context);
    return Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => HabitFormScreen(services: services, habit: habit),
    ));
  }

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  static const _durations = [30, 66, 90];
  static const _defaultReminder = 20 * 60;

  late final _name = TextEditingController(text: _habit?.name);
  late Day _start = _habit?.start ?? _book.today;
  late Day? _end = _habit?.current.end;
  late int? _reminder = _habit?.reminderMinutes;
  SchedulePattern _pattern = SchedulePattern.daily;
  Set<int> _weekdays = {1, 2, 3, 4, 5};
  int _interval = EveryNDays.min;
  int _times = 3;
  String? _problem;
  bool _isSaving = false;
  bool _canNotify = true;

  HabitBook get _book => widget.services.book;
  Habit? get _habit => widget.habit;
  bool get _canMoveStart => _habit?.canMoveStart(_book.today) ?? true;

  Schedule get _schedule => switch (_pattern) {
        SchedulePattern.daily => const Daily(),
        SchedulePattern.weekdays => Weekdays(_weekdays),
        SchedulePattern.everyNDays => EveryNDays(_interval),
        SchedulePattern.timesPerWeek => TimesPerWeek(_times),
      };

  @override
  void initState() {
    super.initState();
    if (_reminder != null) _requestNotifications();
    final schedule = _habit?.current.schedule;
    if (schedule == null) return;
    _pattern = SchedulePattern.of(schedule);
    switch (schedule) {
      case Weekdays(:final days):
        _weekdays = days.toSet();
      case EveryNDays(:final interval):
        _interval = interval;
      case TimesPerWeek(:final times):
        _times = times;
      case Daily():
        break;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = _habit == null;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(isNew ? 'New habit' : 'Edit habit', style: theme.textTheme.headlineMedium),
              _section('Name', [
                TextField(
                  controller: _name,
                  onChanged: (_) => _change(() {}),
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(hintText: 'Read 20 minutes', counterText: ''),
                ),
              ]),
              _section('How often', _scheduleFields(theme)),
              _section('Start date', [
                _pickerField(
                    _start.full, Icons.calendar_today_outlined, _canMoveStart ? _pickStart : null),
              ]),
              _section('End date', [
                _chips([
                  _chip('None', _end == null, () => _end = null),
                  for (final days in _durations)
                    _chip('$days days', _end == _endAfter(days), () => _end = _endAfter(days)),
                ]),
                _pickerField(_end?.full ?? 'Pick a date', Icons.calendar_today_outlined, _pickEnd),
              ]),
              _section('Reminder', [
                _chips([
                  _chip('Off', _reminder == null, () => _reminder = null),
                  _chip('On', _reminder != null, _turnOnReminder),
                ]),
                if (_reminder case final minutes?)
                  _pickerField(formatMinutes(minutes), Icons.schedule_rounded, _pickReminder),
                if (_reminder != null && !_canNotify)
                  Text(
                    'Notifications are off for this app, so this won’t ring. '
                    'Turn them on in your phone’s settings.',
                    style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.error),
                  ),
              ]),
              const SizedBox(height: 24),
              if (_problem case final problem?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(problem,
                        style: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.error)),
                  ),
                ),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: Text(isNew ? 'Add habit' : 'Save changes'),
              ),
              if (!isNew)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Delete habit'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _scheduleFields(ThemeData theme) => [
        _chips([
          for (final pattern in SchedulePattern.values)
            _chip(pattern.label, _pattern == pattern, () => _pattern = pattern),
        ]),
        ...switch (_pattern) {
          SchedulePattern.daily => const [],
          SchedulePattern.weekdays => [
              _chips([
                for (final (index, name) in Weekdays.names.indexed)
                  _chip(name, _weekdays.contains(index + 1), () => _toggleWeekday(index + 1)),
              ]),
            ],
          SchedulePattern.everyNDays => [
              _stepper(theme, _interval, EveryNDays.min, EveryNDays.max, (n) => _interval = n),
            ],
          SchedulePattern.timesPerWeek => [
              _stepper(theme, _times, TimesPerWeek.min, TimesPerWeek.max, (n) => _times = n),
            ],
        },
        if (!_canMoveStart)
          Text('A new pattern applies from today. Past results stay the same.',
              style: theme.textTheme.bodyMedium),
      ];

  void _change(VoidCallback edit) => setState(() {
        edit();
        _problem = null;
      });

  void _turnOnReminder() {
    _reminder ??= _defaultReminder;
    _requestNotifications();
  }

  Future<void> _requestNotifications() async {
    final isAllowed = await widget.services.reminders.requestPermission();
    if (mounted) setState(() => _canNotify = isAllowed);
  }

  void _toggleWeekday(int day) {
    if (!_weekdays.remove(day)) _weekdays.add(day);
  }

  Widget _section(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [Text(title, style: Theme.of(context).textTheme.titleMedium), ...children],
        ),
      );

  Widget _chips(List<Widget> chips) => Wrap(spacing: 8, children: chips);

  Widget _chip(String label, bool isSelected, VoidCallback onSelected) => ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => _change(onSelected),
      );

  Widget _stepper(ThemeData theme, int value, int min, int max, ValueChanged<int> onChanged) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Fewer',
              icon: const Icon(Icons.remove_rounded),
              onPressed: value > min ? () => _change(() => onChanged(value - 1)) : null,
            ),
            Expanded(
              child: Text(_schedule.label,
                  textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            ),
            IconButton(
              tooltip: 'More',
              icon: const Icon(Icons.add_rounded),
              onPressed: value < max ? () => _change(() => onChanged(value + 1)) : null,
            ),
          ],
        ),
      );

  Widget _pickerField(String value, IconData icon, VoidCallback? onTap) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        side: BorderSide(color: theme.colorScheme.outlineVariant, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: theme.colorScheme.onSurface,
        textStyle: theme.textTheme.bodyLarge,
      ),
      child: Row(children: [Expanded(child: Text(value)), Icon(icon, size: 20)]),
    );
  }

  Day _endAfter(int days) => Day.latest(_book.today, _start) + (days - 1);

  Future<Day?> _pickDay(Day initial, Day first) async {
    DateTime local(Day day) => DateTime(day.date.year, day.date.month, day.date.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: local(Day.latest(initial, first)),
      firstDate: local(first),
      lastDate: local(Day.latest(initial, first) + 3650),
    );
    return picked == null ? null : Day.of(picked);
  }

  Future<void> _pickStart() async {
    final day = await _pickDay(_start, _book.today);
    if (day != null && mounted) _change(() => _start = day);
  }

  Future<void> _pickEnd() async {
    final earliest = Day.latest(_book.today, _start);
    final day = await _pickDay(_end ?? earliest, earliest);
    if (day != null && mounted) _change(() => _end = day);
  }

  Future<void> _pickReminder() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminder! ~/ 60, minute: _reminder! % 60),
    );
    if (time != null && mounted) _change(() => _reminder = time.hour * 60 + time.minute);
  }

  Future<void> _save() async {
    final draft = HabitDraft(
      name: _name.text,
      schedule: _schedule,
      start: _start,
      end: _end,
      reminderMinutes: _reminder,
    );
    final problem = draft.problem(_book.today, _habit);
    setState(() {
      _problem = problem;
      _isSaving = problem == null;
    });
    if (problem != null) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final before = _habit;
    if (before == null) {
      final added = await _book.add(draft);
      messenger.showUndo('Habit added', () => _book.remove(added));
    } else {
      await _book.revise(before, draft);
      messenger.showUndo('Changes saved', () => _book.restore(before));
    }
    navigator.pop();
  }

  Future<void> _delete() async {
    final habit = _habit!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: Text('“${habit.name}” and all its history will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (isConfirmed != true) return;
    navigator.popUntil((route) => route.isFirst);
    await _book.remove(habit);
    messenger.showUndo('Habit deleted', () => _book.restore(habit));
  }
}
