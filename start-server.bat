@echo off
REM Start local server for testing - Windows batch file
REM This helps you test your app locally before deploying to Netlify

echo.
echo ============================================
echo    AutoPost Pro - Local Server
echo ============================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Installing Python 3...
    echo Please install Python 3 from: https://python.org
    echo Make sure to check "Add Python to PATH"
    pause
    exit /b 1
)

echo [✓] Python found
echo.
echo Starting local server...
echo.
echo Your app will be available at:
echo   http://localhost:8000
echo.
echo Press Ctrl+C to stop the server
echo.

python -m http.server 8000

pause
