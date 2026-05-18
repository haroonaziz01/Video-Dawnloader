#!/bin/bash

echo "=========================================="
echo " Video Downloader Pro - EXE Builder"
echo "=========================================="
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python3 is not installed"
    echo "Please install Python3"
    exit 1
fi

# Install dependencies
echo "[1/4] Installing dependencies..."
pip3 install -r requirements.txt

# Create templates folder
mkdir -p templates
cp templates/index.html templates/ 2>/dev/null || true

# Build with PyInstaller
echo "[2/4] Building executable with PyInstaller..."
pyinstaller --noconfirm --onefile --windowed --add-data "templates:templates" --name "VideoDownloaderPro" app.py

# Create downloads folder
echo "[3/4] Setting up downloads folder..."
mkdir -p dist/downloads

# Create desktop entry (Linux)
echo "[4/4] Creating desktop entry..."
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    DESKTOP_FILE="$HOME/.local/share/applications/video-downloader.desktop"
    mkdir -p "$(dirname "$DESKTOP_FILE")"
    cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Name=Video Downloader Pro
Exec=$(pwd)/dist/VideoDownloaderPro
Icon=$(pwd)/dist/VideoDownloaderPro
Type=Application
Categories=Network;
EOF
    chmod +x "$DESKTOP_FILE"
    echo "Desktop entry created!"
fi

echo ""
echo "=========================================="
echo " BUILD COMPLETE!"
echo "=========================================="
echo ""
echo "Executable: dist/VideoDownloaderPro"
echo ""
