@echo off
echo ==========================================
echo  Video Downloader Pro - EXE Builder
echo ==========================================
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not installed!
    echo Download from: https://python.org
    pause
    exit /b 1
)
echo [OK] Python found

REM Install dependencies
echo.
echo [1/5] Installing dependencies...
pip install --upgrade flask yt-dlp pyinstaller

REM Check templates
echo.
echo [2/5] Checking files...
if not exist "templates\index.html" (
    echo ERROR: templates/index.html not found!
    pause
    exit /b 1
)
echo [OK] Templates found

REM Clean previous builds
echo.
echo [3/5] Cleaning previous builds...
if exist "build" rmdir /s /q build
if exist "dist" rmdir /s /q dist
if exist "*.spec" del /q *.spec 2>nul
echo [OK] Cleaned

REM Build EXE
echo.
echo [4/5] Building EXE (wait 2-5 minutes)...
pyinstaller --noconfirm --onefile --windowed --add-data "templates;templates" --name "VideoDownloaderPro" --clean app.py

if errorlevel 1 (
    echo ERROR: Build failed!
    pause
    exit /b 1
)
echo [OK] EXE built

REM Create portable package
echo.
echo [5/5] Creating portable package...
set "OUTPUT=VideoDownloaderPro_Portable"
if exist "%OUTPUT%" rmdir /s /q "%OUTPUT%"
mkdir "%OUTPUT%"

copy "dist\VideoDownloaderPro.exe" "%OUTPUT%\"

REM Create START.bat
echo @echo off > "%OUTPUT%\START.bat"
echo echo ========================================== >> "%OUTPUT%\START.bat"
echo echo  Video Downloader Pro >> "%OUTPUT%\START.bat"
echo echo ========================================== >> "%OUTPUT%\START.bat"
echo echo Starting... >> "%OUTPUT%\START.bat"
echo start VideoDownloaderPro.exe >> "%OUTPUT%\START.bat"
echo echo. >> "%OUTPUT%\START.bat"
echo echo If browser doesn't open, visit: http://localhost:5000 >> "%OUTPUT%\START.bat"
echo pause >> "%OUTPUT%\START.bat"

REM Create README
echo VIDEO DOWNLOADER PRO > "%OUTPUT%\README.txt"
echo ========================================== >> "%OUTPUT%\README.txt"
echo. >> "%OUTPUT%\README.txt"
echo HOW TO USE: >> "%OUTPUT%\README.txt"
echo 1. Double-click START.bat or VideoDownloaderPro.exe >> "%OUTPUT%\README.txt"
echo 2. Browser will open automatically >> "%OUTPUT%\README.txt"
echo 3. Paste video URL and download! >> "%OUTPUT%\README.txt"
echo. >> "%OUTPUT%\README.txt"
echo IMPORTANT: Close Chrome/Edge before YouTube downloads >> "%OUTPUT%\README.txt"
echo. >> "%OUTPUT%\README.txt"
echo NO PYTHON REQUIRED ON OTHER COMPUTER! >> "%OUTPUT%\README.txt"

echo.
echo ==========================================
echo  BUILD COMPLETE!
echo ==========================================
echo.
echo Portable Package: %OUTPUT%/
echo.
echo Files created:
echo   - VideoDownloaderPro.exe
echo   - START.bat (easy launcher)
echo   - README.txt
echo.
echo To use on another computer:
echo 1. Copy the "%OUTPUT%" folder
echo 2. Paste on other computer
echo 3. Double-click START.bat
echo.
pause
