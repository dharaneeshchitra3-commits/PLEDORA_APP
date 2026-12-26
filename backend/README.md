# PLEDORA backend (C++ REST API)

## Local
```powershell
cd backend
.\build.ps1
.\pledora_backend.exe 8080
# health check
Invoke-RestMethod http://127.0.0.1:8080/api/health
```

## Public HTTPS deployment (Render)
This repo includes `render.yaml` for a free Render Web Service (HTTPS provided by Render).

1. Push this repo to GitHub.
2. In Render: New + > Blueprint, select the repo.
3. Render builds with `backend/build.ps1` and runs `./pledora_backend $PORT`.
4. Public URL (configured in app): `https://pledora-api.onrender.com/api`

The Flutter app uses this public HTTPS URL by default (`Source-Code/lib/core/app_config.dart`, `publicApiBaseUrl`). Set `useLocalBackend = true` only for local dev.
