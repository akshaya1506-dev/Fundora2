# Fundora Frontend (Flutter)

Cross-platform Flutter frontend for **Fundora** (Application ID: `479`), targeting **Android** and **Web** with responsive Mobile, Tablet, and Desktop layouts plus an iPhone browser preview frame.

## Key Packages
- `http` — REST client for the C++20 backend
- `sqflite` & `path` — local SQLite caching (`fundora_local.db`)
- `shared_preferences` — persistent 7-day session storage
- `json_annotation` / `json_serializable` — JSON model support

## Run & Verify
```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8085
```
