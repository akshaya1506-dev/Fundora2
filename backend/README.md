# Fundora C++20 Backend

C++20 REST API and SQLite3 server for **Fundora** (Application ID: `479`).

## Dependencies
- **SQLite3** (`3.54.1`) — parameterized persistence (`users`, `sessions`, `communities`, `funds`, `contributions`, `expenses`)
- **JsonCpp** (`1.9.8`) — JSON request/response serialization
- **libcurl** (`8.23.0`) — HTTP client support
- **OpenSSL Crypto** (`4.1.0`) — `PBKDF2-HMAC-SHA256` password hashing & random session tokens

## Build & Test
```powershell
cmake --preset windows-ninja
cmake --build --preset windows-ninja
ctest --preset windows-ninja
```

## Run HTTP Server
```powershell
.\build\backend\fundora_server.exe --serve --port 8080 --db database\fundora.db
```
