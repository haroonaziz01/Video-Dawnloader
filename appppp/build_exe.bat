@echo off
echo ==========================================
echo  Video Downloader Pro - EXE Builder
echo ==========================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python from https://python.org
    pause
    exit /b 1
)

REM Install dependencies
echo [1/4] Installing dependencies...
pip install -r requirements.txt

REM Create templates folder structure for PyInstaller
if not exist "templates" mkdir templates
copy index.html templates\

REM Build EXE with PyInstaller
echo [2/4] Building EXE with PyInstaller...
pyinstaller --noconfirm --onefile --windowed --add-data "templates;templates" --icon=icon.ico --name "VideoDownloaderPro" app.py

REM Copy additional files
echo [3/4] Copying additional files...
if not exist "dist\downloads" mkdir "dist\downloads"

REM Create shortcut
echo [4/4] Creating shortcut...
echo Set oWS = WScript.CreateObject("WScript.Shell") > CreateShortcut.vbs
echo sLinkFile = "%USERPROFILE%\Desktop\Video Downloader Pro.lnk" >> CreateShortcut.vbs
echo Set oLink = oWS.CreateShortcut(sLinkFile) >> CreateShortcut.vbs
echo oLink.TargetPath = "%CD%\dist\VideoDownloaderPro.exe" >> CreateShortcut.vbs
echo oLink.WorkingDirectory = "%CD%\dist" >> CreateShortcut.vbs
echo oLink.IconLocation = "%CD%\dist\VideoDownloaderPro.exe,0" >> CreateShortcut.vbs
echo oLink.Description = "Video Downloader Pro" >> CreateShortcut.vbs
echo oLink.Save >> CreateShortcut.vbs
cscript CreateShortcut.vbs >nul 2>&1
del CreateShortcut.vbs

echo.
echo ==========================================
echo  BUILD COMPLETE!
echo ==========================================
echo.
echo EXE Location: dist\VideoDownloaderPro.exe
echo Shortcut created on Desktop
echo.
pause
