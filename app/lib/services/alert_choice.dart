import 'package:flutter/foundation.dart';

import '../models/alert_style.dart';
import '../storage/habit_store.dart';

class AlertChoice extends ValueNotifier<AlertStyle> {
  static const _key = 'alert';

  final HabitStore _store;

  AlertChoice(this._store) : super(AlertStyle.standard);

  Future<void> load() async {
    final saved = await _store.readSetting(_key);
    if (saved != null) value = AlertStyle.values.byName(saved);
  }

  Future<void> choose(AlertStyle style) {
    value = style;
    return _store.writeSetting(_key, style.name);
  }
}
