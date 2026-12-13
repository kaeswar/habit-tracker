class Reminder {
  final DateTime time;
  final List<String> habitNames;

  const Reminder(this.time, this.habitNames);

  int get id => time.millisecondsSinceEpoch ~/ Duration.millisecondsPerMinute;

  String get title =>
      habitNames.length == 1 ? habitNames.single : '${habitNames.length} habits to check in';

  String get body =>
      habitNames.length == 1 ? 'Did you follow it today?' : habitNames.join(', ');
}
