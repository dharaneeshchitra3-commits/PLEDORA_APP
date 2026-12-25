# PLEDORA Project Structure

| Folder | Purpose |
|---|---|
| `Source-Code/` | Flutter (Dart) frontend app |
| `backend/` | C++ REST API server (CMake) |
| `database/` | SQLite schema and seed SQL |
| `assets/` | Brand images and screenshots |
| `scripts/` | Start/stop/development/release batch scripts |
| `downloads/` | Offline resource packs and release downloads |
| `docs/` | Architecture, API, build and deployment documentation |
| `setup/` | Template agent wiring and commit changelog skill |
| `apk/` | Generated signed release APK |
| `config/` | Runtime and deployment configuration |

## Configuration files
- `config/app_config.json` — public/local API URLs and feature flags
- `Source-Code/analysis_options.yaml` — Dart analyzer rules
- `backend/CMakeLists.txt` — C++ build definition
- `opencode.json` — agent wiring
