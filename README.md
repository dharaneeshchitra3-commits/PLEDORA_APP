# PLEDORA

**PLEDORA** is a Culture & Heritage mobile application for the *Cultural Preservation Pledge* topic. It helps users accept, personalize, save, share and track pledges to protect traditional arts, languages, festivals, monuments, food and customs.

## Stack
- **Frontend:** Flutter (Dart), Material 3, responsive layouts
- **Backend:** C++17 REST API (`backend/`)
- **Database:** SQLite (offline-first on device; bundled SQLite in backend)
- **API:** HTTP/HTTPS JSON REST
- **CI/CD:** GitHub Actions build + GitHub Release + QR code

## Features (all 25 prompts implemented)
- Animated cultural splash + guest-only welcome (no login)
- Home dashboard: daily message, pledge highlight, activities, progress, navigation
- Interactive pledge hub (6 heritage pillars) + accept/personalize/save/share
- Daily/weekly challenges with persistent checklists
- Cultural resources catalog with filters and bookmarks
- My Pledges (accepted/pending/completed) with edit/delete
- Personal Reference: notes, bookmarks, commitments
- Cultural Awareness Quiz (MCQ, auto score, explanations, history)
- Guest profile with pledge/activity/quiz/progress stats
- Offline-first local storage; works without internet
- C++ REST endpoints: `/api/health,/pledges,/activities,/resources,/quizzes,/quizzes/results,/progress`

## Run locally
```bat
scripts\start_backend.bat
scripts\start_app_localhost.bat
:: stop
scripts\stop_app_localhost.bat
```
Flutter direct: `cd Source-Code && flutter run` (set `useLocalBackend` in `lib/core/app_config.dart` for localhost).

## Build release APK
```bat
scripts\build_apk.bat
```
Output: `apk/PLEDORA-1.0.0.apk` (signed). Also builds `apk/PLEDORA-1.0.0.aab`.

## Public API (HTTPS)
Configured default: `https://pledora-api.onrender.com/api` (Render blueprint: `render.yaml`, Docker: `backend/Dockerfile`).

## Download
- Direct APK: https://github.com/dharaneeshchitra3-commits/PLEDORA_APP/releases/download/latest/PLEDORA-1.0.0.apk
- QR: `docs/pledora_apk_qr.png`

## Repo
- https://github.com/dharaneeshchitra3-commits/PLEDORA_APP
