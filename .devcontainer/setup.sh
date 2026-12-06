#!/usr/bin/env bash
# تجهيز سيرفر شغل ميسي: البرامج الأساسية + مجلدات الشغل + جلسة tmux
# بيشتغل تلقائيًا أول ما الكود سبيس يتعمل، وينفع تشغله تاني بأمان.
set -o pipefail

LOG="$HOME/setup-log.txt"
: > "$LOG"
exec > >(tee -a "$LOG") 2>&1

echo "=== بداية التجهيز: $(date -u) ==="

export DEBIAN_FRONTEND=noninteractive

echo "--- 1/6 تحديث قائمة الحزم"
sudo apt-get update -y

echo "--- 2/6 تنزيل الحزمة الأساسية"
sudo apt-get install -y \
  ffmpeg imagemagick tesseract-ocr tesseract-ocr-ara poppler-utils qpdf \
  pandoc libreoffice curl wget aria2 tmux nmap tcpdump tshark nginx \
  openssl sqlite3 graphviz jq age make inotify-tools cron hugo espeak-ng fonts-noto-core

echo "--- 3/6 بيئة بايثون"
if [ ! -d "$HOME/venv" ]; then
  python3 -m venv "$HOME/venv"
fi
# shellcheck disable=SC1091
source "$HOME/venv/bin/activate"
python -m pip install -U pip wheel setuptools

echo "--- 4/6 حزم بايثون"
pip install -U yt-dlp demucs piper-tts ffsubsync pandas numpy matplotlib duckdb \
  notebook requests scrapy ocrmypdf faster-whisper argostranslate

echo "--- 5/6 مجلدات الشغل"
mkdir -p "$HOME/work"/{video,audio,images,docs,downloads,outputs,scripts}
mkdir -p "$HOME/work/channels/zill-al-haqiqa" "$HOME/work/channels/zaman-al-fursan"

echo "--- 6/6 إعدادات الشل وجلسة tmux"
if ! grep -q 'MESSI_WORK_ENV' "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<'RC'

# MESSI_WORK_ENV - بيئة شغل ميسي
if [ -f "$HOME/venv/bin/activate" ]; then source "$HOME/venv/bin/activate"; fi
if [ -z "$TMUX" ] && [ -n "$PS1" ] && command -v tmux >/dev/null 2>&1; then
  tmux new-session -A -s work -c "$HOME/work"
fi
RC
fi
tmux new-session -d -s work -c "$HOME/work" 2>/dev/null || true

echo "=== التحقق من البرامج ==="
ffmpeg -version 2>/dev/null | head -1
python3 --version
"$HOME/venv/bin/python" --version
tesseract --version 2>/dev/null | head -1
echo -n "tesseract langs: "; tesseract --list-langs 2>/dev/null | tr '\n' ' '; echo
pandoc --version 2>/dev/null | head -1
libreoffice --version 2>/dev/null | head -1
(magick -version 2>/dev/null || convert -version 2>/dev/null) | head -1
qpdf --version 2>/dev/null | head -1
pdftoppm -v 2>&1 | head -1
tmux -V
sqlite3 --version
jq --version
dot -V 2>&1
aria2c --version 2>/dev/null | head -1
espeak-ng --version 2>/dev/null | head -1
hugo version 2>/dev/null | head -1
echo -n "yt-dlp: "; yt-dlp --version 2>/dev/null
"$HOME/venv/bin/python" -c "import pandas,numpy,matplotlib,duckdb,ocrmypdf,argostranslate,faster_whisper;print('python libs OK')"
echo "=== tmux sessions ==="
tmux ls 2>&1
echo "=== مجلدات الشغل ==="
ls -la "$HOME/work"
echo "=== خلص: $(date -u) ==="
