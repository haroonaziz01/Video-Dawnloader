from flask import Flask, render_template, request, jsonify, send_file
import yt_dlp
import os
import json
from pathlib import Path
import threading
import time
import webbrowser
from threading import Timer

app = Flask(__name__)

# Download directory
DOWNLOAD_DIR = os.path.join(os.path.expanduser("~"), "Downloads", "Video Downloads")
os.makedirs(DOWNLOAD_DIR, exist_ok=True)

# Global progress storage
download_progress = {}

def format_duration(seconds):
    if not seconds:
        return "0:00"
    hrs = int(seconds // 3600)
    mins = int((seconds % 3600) // 60)
    secs = int(seconds % 60)
    if hrs > 0:
        return f"{hrs}:{mins:02d}:{secs:02d}"
    return f"{mins}:{secs:02d}"

def format_size(bytes_size):
    if not bytes_size:
        return "Unknown"
    for unit in ['B', 'KB', 'MB', 'GB']:
        if bytes_size < 1024:
            return f"{bytes_size:.1f} {unit}"
        bytes_size /= 1024
    return f"{bytes_size:.1f} TB"

def get_quality_format(quality):
    """Map quality selection to yt-dlp format string"""
    quality_map = {
        '4k': 'best[height<=2160]',
        '1080p': 'best[height<=1080]',
        '720p': 'best[height<=720]',
        '480p': 'best[height<=480]',
        '360p': 'best[height<=360]',
        '240p': 'best[height<=240]',
        '144p': 'best[height<=144]',
        'best': 'best',
        'audio': 'bestaudio/best'
    }
    return quality_map.get(quality, 'best')

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/api/info', methods=['POST'])
def get_video_info():
    url = request.json.get('url', '')
    platform = request.json.get('platform', 'youtube')

    if not url:
        return jsonify({'success': False, 'error': 'No URL provided'})

    try:
        ydl_opts = {
            'quiet': True,
            'no_warnings': True,
        }

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(url, download=False)

            formats = []
            seen = set()

            # Get video+audio combined formats
            for f in info.get('formats', []):
                if f.get('vcodec') != 'none' and f.get('acodec') != 'none':
                    quality = f.get('format_note', 'unknown')
                    if quality not in seen and quality != 'unknown':
                        seen.add(quality)
                        formats.append({
                            'format_id': f['format_id'],
                            'quality': quality,
                            'ext': f['ext'],
                            'filesize': format_size(f.get('filesize') or f.get('filesize_approx'))
                        })

            # Add best option
            formats.append({
                'format_id': 'best',
                'quality': 'Best Quality (Recommended)',
                'ext': 'mp4',
                'filesize': 'Auto'
            })

            # Add audio only
            formats.append({
                'format_id': 'bestaudio',
                'quality': 'Audio Only (MP3)',
                'ext': 'mp3',
                'filesize': 'Auto'
            })

            return jsonify({
                'success': True,
                'title': info.get('title', 'Unknown'),
                'thumbnail': info.get('thumbnail', ''),
                'duration': format_duration(info.get('duration')),
                'uploader': info.get('uploader', 'Unknown'),
                'formats': formats
            })

    except Exception as e:
        error_msg = str(e)
        if "Sign in" in error_msg:
            return jsonify({
                'success': False, 
                'error': 'YouTube is blocking this video. Try: 1) Update yt-dlp: pip install -U yt-dlp  2) Try a different video  3) Close Chrome/Edge completely'
            })
        return jsonify({'success': False, 'error': error_msg})

@app.route('/api/download', methods=['POST'])
def download_video():
    url = request.json.get('url', '')
    format_id = request.json.get('format_id', 'best')
    platform = request.json.get('platform', 'youtube')
    download_id = str(int(time.time()))

    if not url:
        return jsonify({'success': False, 'error': 'No URL provided'})

    def progress_hook(d):
        if d['status'] == 'downloading':
            download_progress[download_id] = {
                'status': 'downloading',
                'percent': d.get('_percent_str', '0%').strip(),
                'speed': d.get('_speed_str', 'N/A'),
                'eta': d.get('_eta_str', 'N/A'),
                'size': f"{d.get('downloaded_bytes', 0) / 1024 / 1024:.1f} MB / {d.get('total_bytes', 0) / 1024 / 1024:.1f} MB"
            }
        elif d['status'] == 'finished':
            download_progress[download_id] = {
                'status': 'processing',
                'percent': '100%',
                'speed': 'Processing...',
                'eta': 'Almost done',
                'size': 'Finalizing...'
            }

    def do_download():
        try:
            opts = {
                'outtmpl': os.path.join(DOWNLOAD_DIR, '%(title)s.%(ext)s'),
                'progress_hooks': [progress_hook],
                'quiet': True,
                'no_warnings': True,
                'retries': 10,
                'fragment_retries': 10,
            }

            if format_id == 'audio':
                opts.update({
                    'format': 'bestaudio/best',
                    'postprocessors': [{
                        'key': 'FFmpegExtractAudio',
                        'preferredcodec': 'mp3',
                        'preferredquality': '192',
                    }]
                })
            elif format_id == 'best':
                opts['format'] = 'best[height<=720]/best[height<=1080]/best'
            else:
                opts['format'] = get_quality_format(format_id)

            with yt_dlp.YoutubeDL(opts) as ydl:
                info = ydl.extract_info(url, download=True)
                filename = ydl.prepare_filename(info)
                if format_id == 'audio':
                    filename = os.path.splitext(filename)[0] + '.mp3'

                download_progress[download_id] = {
                    'status': 'complete',
                    'filename': os.path.basename(filename),
                    'path': filename
                }
        except Exception as e:
            download_progress[download_id] = {
                'status': 'error',
                'error': str(e)
            }

    thread = threading.Thread(target=do_download)
    thread.start()

    return jsonify({'success': True, 'download_id': download_id})

@app.route('/api/progress/<download_id>')
def get_progress(download_id):
    progress = download_progress.get(download_id, {'status': 'starting', 'percent': '0%'})
    return jsonify(progress)

@app.route('/api/downloads')
def list_downloads():
    files = []
    for f in os.listdir(DOWNLOAD_DIR):
        filepath = os.path.join(DOWNLOAD_DIR, f)
        if os.path.isfile(filepath):
            files.append({
                'name': f,
                'size': format_size(os.path.getsize(filepath)),
                'date': time.ctime(os.path.getmtime(filepath))
            })
    return jsonify(files)

@app.route('/api/open-folder')
def open_folder():
    try:
        if os.name == 'nt':  # Windows
            os.startfile(DOWNLOAD_DIR)
        elif os.name == 'posix':  # Linux/Mac
            import subprocess
            subprocess.Popen(['xdg-open', DOWNLOAD_DIR])
        return jsonify({'success': True})
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)})

def open_browser():
    """Open browser after a short delay"""
    webbrowser.open('http://localhost:5000')

if __name__ == '__main__':
    print("=" * 60)
    print("🎬  VIDEO DOWNLOADER PRO - 3D GLASS EDITION")
    print("=" * 60)
    print(f"📁 Downloads folder: {DOWNLOAD_DIR}")
    print("🚀 Starting server at http://localhost:5000")
    print("🌐 Opening browser automatically...")
    print("⚠️  Close Chrome/Edge before downloading from YouTube")
    print("=" * 60)

    # Open browser after 1.5 seconds
    Timer(1.5, open_browser).start()

    app.run(host='0.0.0.0', port=5000, debug=False)
