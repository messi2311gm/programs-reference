#!/usr/bin/env bash
# تجهيز سيرفر شغل ميسي — بيشتغل تلقائيًا أول ما الكود سبيس يتعمل، وينفع يتشغّل تاني بأمان.
LOG="$HOME/setup-log.txt"
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1
echo "=== بداية التجهيز: $(date -u) ==="
export DEBIAN_FRONTEND=noninteractive

echo "--- 1/6 تحديث قائمة الحزم"
sudo apt-get update -y || true

echo "--- 2/6 الحزمة الأساسية"
sudo apt-get install -y ffmpeg imagemagick tesseract-ocr tesseract-ocr-ara poppler-utils qpdf pandoc libreoffice curl wget aria2 tmux nmap tcpdump tshark nginx openssl sqlite3 graphviz jq make inotify-tools cron hugo espeak-ng fonts-noto-core || echo "تحذير: فيه حزم apt ما اتنزلتش"

echo "--- 3/6 بيئة بايثون"
if [ ! -d "$HOME/venv" ]; then python3 -m venv "$HOME/venv"; fi
source "$HOME/venv/bin/activate"
python -m pip install -U pip wheel setuptools

echo "--- 4/6 حزم بايثون"
pip install -U yt-dlp demucs piper-tts ffsubsync pandas numpy matplotlib duckdb notebook requests scrapy ocrmypdf faster-whisper argostranslate

echo "--- 5/6 مجلدات الشغل"
mkdir -p "$HOME/work"/{video,audio,images,docs,downloads,outputs,scripts}
mkdir -p "$HOME/work/channels/zill-al-haqiqa" "$HOME/work/channels/zaman-al-fursan"

echo "--- 6/6 الشل وجلسة tmux"
if ! grep -q 'MESSI_WORK_ENV' "$HOME/.bashrc" 2>/dev/null; then
  printf '\n# MESSI_WORK_ENV\nif [ -f "$HOME/venv/bin/activate" ]; then source "$HOME/venv/bin/activate"; fi\nif [ -z "$TMUX" ] && [ -n "$PS1" ] && command -v tmux >/dev/null 2>&1; then tmux new-session -A -s work -c "$HOME/work"; fi\n' >> "$HOME/.bashrc"
fi
command -v tmux >/dev/null 2>&1 && { tmux new-session -d -s work -c "$HOME/work" 2>/dev/null || true; }

echo "=== التحقق ==="
for c in ffmpeg tesseract pandoc soffice convert dot qpdf tmux sqlite3 hugo; do printf "%s: " "$c"; command -v "$c" || echo "ناقص"; done
tesseract --list-langs 2>/dev/null | tr '\n' ' '; echo
"$HOME/venv/bin/python" -c "import pandas,duckdb,ocrmypdf,faster_whisper,argostranslate;print('python libs OK')"
tmux ls 2>&1
ls "$HOME/work"
echo "=== خلص: $(date -u) ==="
