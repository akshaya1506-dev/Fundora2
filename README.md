# Fundora

<p align="center">
  <img src="assets/images/fundora_logo.png" alt="Fundora Logo" width="380" />
</p>

> **Platform:** Android & Web (Flutter frontend) + C++20 backend (CMake)  
> **Database:** SQLite3  
> **Status:** Initial scaffold verified

---

## Project Structure

```text
.
├── frontend/           # Flutter application (project name: fundora, org: com.fundora)
├── backend/            # C++20 backend library, server executable, and unit tests
├── database/           # SQLite schema (schema.sql) and default seed data (seed.sql)
├── assets/             # App images, icons, and screenshots
├── CMakeLists.txt      # Root CMake configuration
├── Source-Code/        # Template Flutter directory
├── apk/                # Release APK / AAB outputs
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Project setup scripts & workflow instructions
├── CHANGELOG.md        # Progression log
└── README.md           # Project overview
```

---

## Build & Verify

### Frontend (Flutter)
```powershell
cd frontend
flutter pub get
flutter analyze
flutter test
```

### Backend (C++ / CMake)
```powershell
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
.\build\backend\fundora_server.exe --health-check
```

### Database (SQLite3)
```powershell
sqlite3 database/fundora.db ".read database/schema.sql"
sqlite3 database/fundora.db ".read database/seed.sql"
```

---

## Changelog

View the full commit progression in [CHANGELOG.md](CHANGELOG.md).
