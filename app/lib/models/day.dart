extension type const Day(int number) {
  factory Day.of(DateTime time) => Day(
        DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay,
      );

  factory Day.today() => Day.of(DateTime.now());

  DateTime get date => DateTime.utc(1970, 1, 1 + number);
  int get weekday => date.weekday;
  Day get monday => this - (weekday - 1);

  Day operator +(int days) => Day(number + days);
  Day operator -(int days) => Day(number - days);
  bool operator <(Day other) => number < other.number;
  bool operator <=(Day other) => number <= other.number;
  bool operator >(Day other) => number > other.number;
  bool operator >=(Day other) => number >= other.number;

  int since(Day other) => number - other.number;

  static Day latest(Day a, Day b) => a > b ? a : b;
  static Day earliest(Day a, Day? b) => b != null && b < a ? b : a;
}
