# SQLite Persistence

PLEDORA is **offline-first**. All user data is stored in SQLite (`pledora.db`) on the Android device via `sqflite` and survives app restarts.

## Tables (`database/schema.sql` and `LocalDatabase.init`)
| Table | Stores |
|---|---|
| `pledges` | Accepted / pending / completed cultural preservation pledges |
| `challenges` | Daily & weekly challenge completion flags |
| `notes` | Personal reference notes and commitments |
| `bookmarks` | Favourite cultural resource IDs |
| `quiz_results` | Cultural Awareness Quiz scores and timestamps |

Progress (active pledges, completed activities, best quiz score) is derived directly from these persisted tables, so it recomputes correctly after every restart.

On non-mobile test hosts where `sqflite` is unavailable, `LocalDatabase` falls back to an in-memory store so unit tests still verify the same persistence contract.
