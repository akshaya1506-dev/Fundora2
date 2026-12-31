# apk/

Release APKs for **Fundora** (Application ID: `479`) are copied here after building.

- **Latest Build:** `fundora-1.0.0.apk` (`52.1 MB` / `54,631,328` bytes)
- **Source Build Output:** `frontend/build/app/outputs/flutter-apk/app-release.apk`

```powershell
cd ..\frontend
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\fundora-1.0.0.apk -Force
```

Install on a connected Android phone with `adb install -r fundora-1.0.0.apk`, or copy `fundora-1.0.0.apk` directly to the device and install via Files.
