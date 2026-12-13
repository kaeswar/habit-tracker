import 'package:material_ui/material_ui.dart';

import '../storage/habit_store.dart';

class ThemeChoice extends ValueNotifier<ThemeMode> {
  static const _key = 'theme';

  final HabitStore _store;

  ThemeChoice(this._store) : super(ThemeMode.system);

  Future<void> load() async {
    final saved = await _store.readSetting(_key);
    if (saved != null) value = ThemeMode.values.byName(saved);
  }

  Future<void> choose(ThemeMode mode) {
    value = mode;
    return _store.writeSetting(_key, mode.name);
  }
}
