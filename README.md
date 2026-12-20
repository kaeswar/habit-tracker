<p align="center">
  <img src="design/logo.png" width="96" alt="K's Habit Tracker logo">
</p>

<h1 align="center">K's Habit Tracker</h1>

<p align="center">A small, private daily habit tracker for Android.<br>No account, no internet access, no ads. Your habits stay on your phone.</p>

<p align="center">
  <img src="docs/screenshots/today.png" width="240" alt="Today screen">
  <img src="docs/screenshots/reports.png" width="240" alt="Reports screen">
  <img src="docs/screenshots/new-habit.png" width="240" alt="New habit screen">
</p>

## Features

- **Today at a glance**: mark each habit due today as done, partly done or not done. Switch to *Yesterday* to fill in what you forgot.
- **Flexible schedules**: every day, on chosen weekdays, every N days, or X times a week. Give a habit an end date and extend it later.
- **Honest scoring**: a day with no entry counts as missed and a partial day counts as 50%. Reports show the days you followed out of the total as well as the percentage.
- **Reports**: results for the last 7 days, 30 days or all time, recent full weeks, and a breakdown by habit.
- **Reminders**: a reminder time for each habit. Choose one sound for all of them: *Standard* (a short tone, silent when the phone is on silent) or *Alarm* (rings for up to a minute, even on silent).
- **Backup and restore**: save your habits to a file and restore them on the same or another phone.
- **Light and dark themes**.

## Install

The app is not on the Play Store. **[Download the latest APK](https://github.com/kaeswar/habit-tracker/releases/latest)** from Releases.

1. Open the APK on your phone. Android 7 or newer is needed.
2. If Android blocks unknown apps, allow installs from that source and go back.
3. Tap **Install**, then open the app and tap **+** to add your first habit.

To update, install the new APK over the old one. Uninstalling first deletes your habits.

## Build from source

The app is written in Flutter and stores its data in SQLite.

```
cd app
flutter pub get
flutter test
flutter build apk --release
```

The code layout is described in [app/README.md](app/README.md).

## Buy me a coffee ☕

The app is free to use. If it helps you, you can buy me something by UPI, any amount you like. In the app, tap the ☕ button on the Today screen.

UPI ID: **`kaeswar@okicici`**

Scan a code with any UPI app (GPay, PhonePe, Paytm, BHIM). The amount is filled in for you.

| Breakfast | Lunch | Beer | Buffet |
|:---:|:---:|:---:|:---:|
| <img src="docs/upi/upi-50.png" width="150" alt="Pay Rs 50 by UPI"> | <img src="docs/upi/upi-100.png" width="150" alt="Pay Rs 100 by UPI"> | <img src="docs/upi/upi-300.png" width="150" alt="Pay Rs 300 by UPI"> | <img src="docs/upi/upi-500.png" width="150" alt="Pay Rs 500 by UPI"> |
| ₹50 | ₹100 | ₹300 | ₹500 |

## Privacy

The app has no internet permission, so nothing leaves your phone. If you uninstall the app or lose your phone without a backup file, your habits are gone.
