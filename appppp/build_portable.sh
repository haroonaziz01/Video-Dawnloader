#!/bin/bash

echo "=========================================="
echo " Video Downloader Pro - EXE Builder"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Python
if ! command -v python &> /dev/null && ! command -v python3 &> /dev/null; then
    echo "${RED}ERROR: Python not found!${NC}"
    echo "Install from: https://python.org"
    exit 1
fi

PYTHON_CMD=$(command -v python3 || command -v python)
echo "✓ Python found: $PYTHON_CMD"

# Check pip
if ! command -v pip &> /dev/null && ! command -v pip3 &> /dev/null; then
    echo "${RED}ERROR: pip not found!${NC}"
    exit 1
fi

PIP_CMD=$(command -v pip3 || command -v pip)
echo "✓ pip found: $PIP_CMD"

# Install/upgrade dependencies
echo ""
echo "${YELLOW}[1/5] Installing dependencies...${NC}"
$PIP_CMD install --upgrade flask yt-dlp pyinstaller

# Create templates directory if not exists
if [ ! -d "templates" ]; then
    mkdir -p templates
    echo "${RED}WARNING: templates folder not found!${NC}"
    echo "Please make sure index.html is in templates/ folder"
    exit 1
fi

echo "✓ Templates folder found"

# Clean previous builds
echo ""
echo "${YELLOW}[2/5] Cleaning previous builds...${NC}"
rm -rf build dist *.spec 2>/dev/null
echo "✓ Cleaned"

# Build EXE
echo ""
echo "${YELLOW}[3/5] Building EXE (this may take 2-5 minutes)...${NC}"

# Determine separator based on OS
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
    # Windows (Git Bash)
    SEP=";"
else
    # Linux/Mac
    SEP=":"
fi

pyinstaller     --noconfirm     --onefile     --windowed     --add-data "templates${SEP}templates"     --name "VideoDownloaderPro"     --clean     app.py

if [ $? -ne 0 ]; then
    echo "${RED}ERROR: Build failed!${NC}"
    exit 1
fi

echo "✓ EXE built successfully"

# Create portable package
echo ""
echo "${YELLOW}[4/5] Creating portable package...${NC}"

# Create output directory
OUTPUT_DIR="VideoDownloaderPro_Portable"
rm -rf "$OUTPUT_DIR" 2>/dev/null
mkdir -p "$OUTPUT_DIR"

# Copy files
cp "dist/VideoDownloaderPro.exe" "$OUTPUT_DIR/"

# Create a simple launcher script
cat > "$OUTPUT_DIR/START.bat" << 'EOF'
@echo off
echo ==========================================
echo  Video Downloader Pro
echo ==========================================
echo Starting application...
echo.
start VideoDownloaderPro.exe
echo.
echo If browser doesn't open automatically,
echo manually visit: http://localhost:5000
echo.
pause
EOF

# Create README for portable version
cat > "$OUTPUT_DIR/README.txt" << 'EOF'
VIDEO DOWNLOADER PRO - PORTABLE VERSION
========================================

HOW TO USE:
1. Double-click "START.bat" or "VideoDownloaderPro.exe"
2. Browser will open automatically
3. Paste video URL and download!

IMPORTANT:
- Close Chrome/Edge before downloading from YouTube
- Downloads save to: Downloads/Video Downloads/
- No need to install Python!

SUPPORTED SITES:
- YouTube, Facebook, Instagram, TikTok
- And 1000+ more sites!

TROUBLESHOOTING:
- If app doesn't start: Install Visual C++ Redistributable
  from: https://aka.ms/vs/17/release/vc_redist.x64.exe
- If YouTube fails: Close all Chrome/Edge windows

Built with Flask + yt-dlp
EOF

echo "✓ Portable package created"

# Final summary
echo ""
echo "${GREEN}==========================================${NC}"
echo "${GREEN}  BUILD COMPLETE!${NC}"
echo "${GREEN}==========================================${NC}"
echo ""
echo "📁 Portable Package: $OUTPUT_DIR/"
echo ""
echo "Files:"
echo "  - VideoDownloaderPro.exe (Main app)"
echo "  - START.bat (Easy launcher)"
echo "  - README.txt (Instructions)"
echo ""
echo "${YELLOW}To use on another computer:${NC}"
echo "1. Copy the '$OUTPUT_DIR' folder"
echo "2. Paste on other computer (Desktop/Downloads)"
echo "3. Double-click START.bat"
echo ""
echo "${GREEN}Done!${NC}"
