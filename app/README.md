# K’s Habit Tracker

A minimal daily habit tracker for Android. All data stays on the phone, in SQLite, unless you save a backup file.

- `lib/models` – habits, schedules and scoring results
- `lib/services` – scoring, app state, theme, reminders, backup format
- `lib/storage` – SQLite and backup files
- `lib/ui` – screens and widgets
- `../design/make_logo.py` – redraws the logo and all launcher icons

```
flutter test
flutter build apk --release
```

Release builds are signed with the key in `~/keys/ks-habit-tracker`. Every update must use that same key.
