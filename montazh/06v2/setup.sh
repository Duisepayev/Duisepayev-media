# usage: bash setup.sh "<head mp4 url>"
set -e; cd ~; mkdir -p s6 cv stock z; R=https://raw.githubusercontent.com/Duisepayev/Duisepayev-media/claude/project-thread-mori4v/montazh/06v2
for f in render.py align.py script06.txt mix.py; do curl -sfL -o s6/$f $R/$f; done
cd z; curl -sL -o code.zip https://resource2.heygen.ai/document/49bd09112ef249ff94e93894ff705057/original.zip; unzip -oq code.zip -d code || true
curl -sL -o sfx.zip https://resource2.heygen.ai/document/500b4cd1bf7b42a38e952f099d27140e/original.zip; unzip -oq sfx.zip -d sfx || true
curl -sL -o s7.zip https://resource2.heygen.ai/document/927e25e53964404ea17e2868859627f6/original.zip; unzip -oq s7.zip -d s7 || true
find ~/z -maxdepth 4 | head -60
cd ~/s6; curl -sfL -o head.mp4 "$1"
G=https://github.com/google/fonts/raw/main/ofl; cd ~/cv
curl -sfL -o Oswald.ttf "$G/oswald/Oswald%5Bwght%5D.ttf" & curl -sfL -o Montserrat.ttf "$G/montserrat/Montserrat%5Bwght%5D.ttf" & curl -sfL -o JBMono.ttf "$G/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf" &
cd ~/stock; for i in 4911 4908 1808 4915 4801 4907 13168 9173 39852 9075 3574 27912 42119 49939; do (curl -sf -o c$i.mp4 https://assets.mixkit.co/videos/$i/$i-1080.mp4 || curl -sf -o c$i.mp4 https://assets.mixkit.co/videos/$i/$i-720.mp4) & done; wait
cd ~; pip install -q --target ~/py faster-whisper >/dev/null 2>&1
ffmpeg -loglevel error -y -i s6/head.mp4 -ac 1 -ar 16000 -f s16le s6/a.raw
cat > w.py <<'PY'
import numpy as np, json
from faster_whisper import WhisperModel
a=np.fromfile('/home/user/s6/a.raw',np.int16).astype(np.float32)/32768
m=WhisperModel('small',device='cpu',compute_type='int8')
segs,_=m.transcribe(a,language='ru',word_timestamps=True)
json.dump([(w.start,w.end,w.word.strip()) for s in segs for w in s.words],open('/home/user/s6/words.json','w'),ensure_ascii=False)
PY
PYTHONPATH=~/py /usr/bin/python3 w.py 2>/dev/null
python3 s6/align.py s6/script06.txt s6/words.json s6/sub.srt
ls ~/stock | wc -l; ls -la ~/s6; head -c 600 s6/sub.srt
