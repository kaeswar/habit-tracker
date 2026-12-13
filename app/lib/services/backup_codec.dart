import 'dart:convert';

import '../models/day.dart';
import '../models/habit.dart';
import '../models/mark.dart';
import '../models/phase.dart';
import '../models/schedule.dart';

class BackupCodec {
  static const _app = 'ks-habit-tracker';
  static const _version = 1;

  const BackupCodec();

  String encode(Iterable<Habit> habits) => const JsonEncoder.withIndent('  ').convert({
        'app': _app,
        'version': _version,
        'habits': [for (final habit in habits) _habitToJson(habit)],
      });

  List<Habit> decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const FormatException('This isn’t a habit backup file.');
    }
    if (json is! Map || json['app'] != _app) {
      throw const FormatException('This isn’t a habit backup file.');
    }
    if (json['version'] != _version) {
      throw const FormatException('This backup was made by a newer version of the app.');
    }
    try {
      return [for (final habit in json['habits'] as List) _habitFromJson(habit as Map)];
    } catch (_) {
      throw const FormatException('This backup file is damaged.');
    }
  }

  Map<String, Object?> _habitToJson(Habit habit) => {
        'id': habit.id,
        'name': habit.name,
        'reminderMinutes': habit.reminderMinutes,
        'phases': [
          for (final phase in habit.phases)
            {
              'start': _dayToText(phase.start),
              'end': phase.end == null ? null : _dayToText(phase.end!),
              'schedule': phase.schedule.code,
            },
        ],
        'marks': {
          for (final day in habit.marks.keys.toList()..sort((a, b) => a.since(b)))
            _dayToText(day): habit.marks[day]!.name,
        },
      };

  Habit _habitFromJson(Map<dynamic, dynamic> json) {
    final phases = [
      for (final phase in json['phases'] as List)
        Phase(
          start: _dayFromText(phase['start'] as String),
          end: phase['end'] == null ? null : _dayFromText(phase['end'] as String),
          schedule: Schedule.decode(phase['schedule'] as String),
        ),
    ];
    if (phases.isEmpty) throw const FormatException('A habit has no dates');
    return Habit(
      id: json['id'] as int,
      name: json['name'] as String,
      reminderMinutes: json['reminderMinutes'] as int?,
      phases: phases,
      marks: {
        for (final MapEntry(:key, :value) in (json['marks'] as Map).entries)
          _dayFromText(key as String): Mark.values.byName(value as String),
      },
    );
  }

  String _dayToText(Day day) => day.date.toIso8601String().substring(0, 10);

  Day _dayFromText(String text) => Day.of(DateTime.parse(text));
}
