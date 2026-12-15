# Journal Habit Tracker

A Flutter habit and journaling app built around a complex
relational database.

Built for the AQA A-level Computer Science NEA (2026).

## Database design

SQLite via `sqflite`.

| Area | Tables |
| --- | --- |
| Profiles & auth | `profiles`, `profile_authentications` |
| Habits | `habits`, `habit_details`, `percentage_habit_details` |
| Entries & journal | `entries`, `repeating_action_entries`, `percentage_habit_entries`, `journal_habit_questions`, `journal_question_entries` |
| Notifications | `notifications`, `notification_days`, `notification_id_counter` |
| Routines | `routines`, `routine_tasks` |

<a href="docs/images/er-diagram.png" target="_blank">
  <img src="docs/images/er-diagram.png" width="1000" alt="Database Design">
</a>

### Auth storage

Private profile passwords are hashed with PBKDF2-HMAC-SHA256 (600,000 iterations) and a 128-bit Random.secure() salt, stored base64 alongside the hash in profile_authentications.

## Screenshots

| Habits | Habit entry | Analytics |
| :---: | :---: | :---: |
| <img src="docs/images/habits.png" alt="Habits list showing active habits with completion counts" width="250"> | <img src="docs/images/entry.png" alt="Logging an entry for a habit, with the date and time completed" width="250"> | <img src="docs/images/analytics.png" width="250"> |

## Getting started

Prerequisites: the Flutter SDK. Clone and install dependencies:

```powershell
git clone https://github.com/bielawski-m/journal_habit_tracker.git
cd journal_habit_tracker
flutter pub get
```

### Running the app

JDK 17 is required (Gradle 8.12 / AGP 8.9.1)
Android Virtual Device, or emulator, also required.

```powershell
winget install EclipseAdoptium.Temurin.17.JDK
# open a new terminal and then verify this shows 17.x:
java -version
# if it doesn't, set it for this session:
$env:JAVA_HOME = (Get-ChildItem "C:\Program Files\Eclipse Adoptium\jdk-17*").FullName

flutter doctor --android-licenses
flutter devices                                      
flutter run -d [emulator-xxxx id]
```
