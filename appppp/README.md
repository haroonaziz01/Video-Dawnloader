# 🎬 Video Downloader Pro - 3D Glass Edition

Stunning 3D Glass Morphism UI ke saath video downloader app. 
YouTube, Facebook, Instagram, TikTok se videos download karo!

## ✨ Features

- 🎨 **3D Glass Morphism UI** - Real glass effect with backdrop-filter
- 🔄 **3D Tilt Effect** - Mouse move par card 3D mein rotate hota hai
- 🫧 **Animated Background** - Gradient animation + floating bubbles
- 📊 **Quality Dropdown** - 144p se 4K + Audio Only option
- 🌐 **Platform Selector** - YouTube, Facebook, Instagram, TikTok
- 📈 **Progress Animation** - Glass-style progress bar with glow
- 📱 **Responsive** - Mobile-friendly design
- ⚡ **Auto Browser Open** - App run karte hi browser open
- 📁 **Download History** - Recent downloads track karo

## 🚀 Setup (Sirf 2 Steps)

### Step 1: Dependencies Install Karo
```bash
pip install -r requirements.txt
```

### Step 2: App Run Karo
```bash
python app.py
```

Browser automatically open hoga: `http://localhost:5000`

## 🔨 EXE File Banana (Windows)

### Method 1: Auto Build Script
```bash
build_exe.bat
```

### Method 2: Manual Build
```bash
pip install pyinstaller
pyinstaller --noconfirm --onefile --windowed --add-data "templates;templates" --name "VideoDownloaderPro" app.py
```

### Linux/Mac
```bash
chmod +x build_exe.sh
./build_exe.sh
```

## ⚠️ Important Notes

1. **Chrome/Edge band karke** download karo (YouTube block karta hai)
2. Agar error aaye to: `pip install -U yt-dlp`
3. Audio ke liye **FFmpeg** chahiye (optional)
4. Python 3.8+ required

## 🔧 Troubleshooting

**"403 Forbidden" Error?**
- Chrome/Edge completely close karo
- `pip install -U yt-dlp` run karo
- VPN off karo

**"Python not found" Error?**
- Python install karo: https://python.org
- "Add to PATH" check karo during install

**Video nahi mil rahi?**
- Koi aur video try karo
- "Best Quality (Recommended)" select karo

## 📁 File Structure

```
video_downloader_3d/
├── app.py              # Main Flask application
├── templates/
│   └── index.html      # 3D Glass UI
├── requirements.txt    # Dependencies
├── build_exe.bat      # Windows EXE builder
├── build_exe.sh       # Linux/Mac builder
└── README.md          # This file
```

---
Built with ❤️ by Haroon Aziz
