import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'services/alert_choice.dart';
import 'services/habit_book.dart';
import 'services/reminder_service.dart';
import 'services/theme_choice.dart';
import 'storage/backup_files.dart';
import 'ui/app_theme.dart';
import 'ui/home_shell.dart';

class AppServices {
  final HabitBook book;
  final ThemeChoice theme;
  final AlertChoice alert;
  final ReminderService reminders;
  final BackupFiles files;

  const AppServices({
    required this.book,
    required this.theme,
    required this.alert,
    required this.reminders,
    required this.files,
  });
}

class AppScope extends InheritedNotifier<HabitBook> {
  final AppServices services;

  AppScope({super.key, required this.services, required super.child})
      : super(notifier: services.book);

  static HabitBook bookOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;
}

class HabitTrackerApp extends StatefulWidget {
  static const name = 'K’s Habit Tracker';

  final AppServices services;

  const HabitTrackerApp({super.key, required this.services});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshDay);
    _waitForMidnight();
  }

  void _refreshDay() {
    widget.services.book.refresh();
    _waitForMidnight();
  }

  void _waitForMidnight() {
    final now = DateTime.now();
    _midnight?.cancel();
    _midnight = Timer(DateTime(now.year, now.month, now.day + 1).difference(now), _refreshDay);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  SystemUiOverlayStyle _systemBars(Brightness theme) {
    final base = theme == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return base.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness:
          theme == Brightness.dark ? Brightness.light : Brightness.dark,
    );
  }

  @override
  Widget build(BuildContext context) => AppScope(
        services: widget.services,
        child: ValueListenableBuilder(
          valueListenable: widget.services.theme,
          builder: (context, mode, _) => MaterialApp(
            title: HabitTrackerApp.name,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            builder: (context, child) => AnnotatedRegion(
              value: _systemBars(Theme.of(context).brightness),
              child: child!,
            ),
            home: const HomeShell(),
          ),
        ),
      );
}
