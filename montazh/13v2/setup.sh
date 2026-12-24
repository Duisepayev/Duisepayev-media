# usage: bash setup.sh "<head mp4 url>" "<sfx.zip url: get_asset 500b4cd1bf7b42a38e952f099d27140e>"
set -e; mkdir -p ~/s13/sfx ~/cv ~/stock; R=https://raw.githubusercontent.com/Duisepayev/Duisepayev-media/claude/project-thread-mori4v/montazh/13v2
cd ~/s13; for f in render.py align.py mix.py script13.txt b1.jpg b2.jpg; do curl -sfL -o $f $R/$f & done
curl -sfL -o head.mp4 "$1" &
curl -sfL -o music.mp3 https://resource2.heygen.ai/audio/08bbb02723c24f309346e8489ac3dbea/original.mp3 &
curl -sfL -o sfx.zip "$2" &
G=https://github.com/google/fonts/raw/main/ofl
curl -sfL -o ~/cv/Oswald.ttf "$G/oswald/Oswald%5Bwght%5D.ttf" & curl -sfL -o ~/cv/Montserrat.ttf "$G/montserrat/Montserrat%5Bwght%5D.ttf" & curl -sfL -o ~/cv/JBMono.ttf "$G/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf" &
for i in 48159 4915 796 33338 41930 41813 4895; do (curl -sf -o ~/stock/c$i.mp4 https://assets.mixkit.co/videos/$i/$i-1080.mp4 || curl -sf -o ~/stock/c$i.mp4 https://assets.mixkit.co/videos/$i/$i-720.mp4) & done
pip install -q --target ~/py faster-whisper >/dev/null 2>&1 &
wait
unzip -oqj sfx.zip '*.wav' -d sfx
for n in 1 2; do ffmpeg -loglevel error -y -i b$n.jpg -vf "scale=1200:-2,zoompan=z='1+0.0008*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=150:s=1080x1920:fps=25" -pix_fmt yuv420p ~/stock/c9000$n.mp4; done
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
python3 align.py script13.txt words.json sub.srt
ls -la . ~/stock; cat sub.srt
