# usage: bash setup.sh "<head mp4 url>" "<sfx.zip url: get_asset 500b4cd1bf7b42a38e952f099d27140e>" "<music url: get_asset 08bbb02723c24f309346e8489ac3dbea>"
set -e; mkdir -p ~/s14/sfx ~/cv ~/stock; R=https://raw.githubusercontent.com/Duisepayev/Duisepayev-media/claude/project-thread-mori4v/montazh/14v2
cd ~/s14; for f in render.py align.py mix.py script14.txt cut.py; do curl -sfL -o $f $R/$f & done
curl -sfL -o head.mp4 "$1" &
curl -sfL -o music.mp3 "$3" &
curl -sfL -o sfx.zip "$2" &
G=https://github.com/google/fonts/raw/main/ofl
curl -sfL -o ~/cv/Oswald.ttf "$G/oswald/Oswald%5Bwght%5D.ttf" & curl -sfL -o ~/cv/Montserrat.ttf "$G/montserrat/Montserrat%5Bwght%5D.ttf" & curl -sfL -o ~/cv/JBMono.ttf "$G/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf" &
for i in 33639 33634 33518 33633 4832 33167 34707 11446 33125 25516 47016 41813 4895; do (curl -sf -o ~/stock/c$i.mp4 https://assets.mixkit.co/videos/$i/$i-1080.mp4 || curl -sf -o ~/stock/c$i.mp4 https://assets.mixkit.co/videos/$i/$i-720.mp4) & done
pip install -q --target ~/py faster-whisper >/dev/null 2>&1 &
wait
unzip -oqj sfx.zip '*.wav' -d sfx
ffmpeg -loglevel error -y -i head.mp4 -ac 1 -ar 16000 -f s16le a.raw
cat > w.py <<'PY'
import numpy as np, json
from faster_whisper import WhisperModel
a=np.fromfile('a.raw',np.int16).astype(np.float32)/32768
segs,_=WhisperModel('small',device='cpu',compute_type='int8').transcribe(a,language='ru',word_timestamps=True)
W=[(w.start,w.end,w.word.strip()) for s in segs for w in s.words]
json.dump(W,open('words.json','w'),ensure_ascii=False); print(' '.join(w[2] for w in W))
PY
PYTHONPATH=~/py /usr/bin/python3 w.py 2>/dev/null
mv words.json words0.json; python3 cut.py; mv head.mp4 head0.mp4; mv headc.mp4 head.mp4; ffmpeg -loglevel error -y -i head.mp4 -ac 1 -ar 16000 -f s16le a.raw; PYTHONPATH=~/py /usr/bin/python3 w.py 2>/dev/null
python3 align.py script14.txt words.json sub.srt
ls -la . ~/stock; cat sub.srt
