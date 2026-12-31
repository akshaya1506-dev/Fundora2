@echo off
setlocal
title Fundora Local Launcher

set "ROOT_DIR=%~dp0"
if "%ROOT_DIR:~-1%"=="\" set "ROOT_DIR=%ROOT_DIR:~0,-1%"

set "BACKEND_EXE=%ROOT_DIR%\build\backend\fundora_server.exe"
set "DB_PATH=%ROOT_DIR%\database\fundora.db"
set "FRONTEND_DIR=%ROOT_DIR%\frontend"

echo ==================================================
echo   Fundora - Local C++ Backend + Flutter Web
echo ==================================================

if not exist "%BACKEND_EXE%" (
    echo [1/3] Building Fundora C++ backend...
    cmake -S "%ROOT_DIR%" -B "%ROOT_DIR%\build" -G Ninja
    if errorlevel 1 (
        echo ERROR: CMake configure failed.
        pause
        exit /b 1
    )
    cmake --build "%ROOT_DIR%\build"
    if errorlevel 1 (
        echo ERROR: C++ backend build failed.
        pause
        exit /b 1
    )
) else (
    echo [1/3] C++ backend binary found.
)

echo [2/3] Starting C++ REST API & SQLite server on http://0.0.0.0:8080 ...
start "Fundora C++ Backend (8080)" cmd /k "cd /d "%ROOT_DIR%" && "%BACKEND_EXE%" --serve --host 0.0.0.0 --port 8080 --db "%DB_PATH%""

timeout /t 2 /nobreak >nul

echo [3/3] Starting Flutter Web with iPhone Preview Frame on http://localhost:8085 ...
cd /d "%FRONTEND_DIR%"
start "" "http://localhost:8085"
flutter run -d chrome --web-port=8085

endlocal
