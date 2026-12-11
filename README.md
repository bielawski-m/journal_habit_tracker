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

### Auth storage

Private profile passwords are hashed with PBKDF2-HMAC-SHA256 (600,000 iterations) and a 128-bit Random.secure() salt, stored base64 alongside the hash in profile_authentications.


## Getting started

Prerequisites: the Flutter SDK.

```bash
git clone https://github.com/bielawski-m/journal_habit_tracker.git
cd journal_habit_tracker
flutter pub get
flutter run
```

## License

MIT - see [LICENSE](LICENSE).