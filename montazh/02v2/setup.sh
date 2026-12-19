# usage: bash setup.sh "<head mp4 url>"
set -e; cd ~; mkdir -p s2 cv stock z; R=https://raw.githubusercontent.com/Duisepayev/Duisepayev-media/claude/project-thread-mori4v/montazh/02v2
for f in render.py align.py script02.txt; do curl -sfL -o s2/$f $R/$f; done
cd z; curl -sL -o s2b.zip https://resource2.heygen.ai/document/b7f21a4576714b74a107dad8501bc971/original.zip; unzip -oq s2b.zip -d s2b
cp s2b/music.mp3 s2b/mix-s2.py ~/s2/; cp -r s2b/sfx ~/s2/; curl -sfL -o ~/s2/can1.png "$(cat s2b/urls/can)"
cd ~/s2; curl -sfL -o head.mp4 "$1"
G=https://github.com/google/fonts/raw/main/ofl; cd ~/cv
curl -sfL -o Oswald.ttf "$G/oswald/Oswald%5Bwght%5D.ttf" & curl -sfL -o Montserrat.ttf "$G/montserrat/Montserrat%5Bwght%5D.ttf" & curl -sfL -o JBMono.ttf "$G/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf" &
cd ~/stock; for i in 236 4442 4000 796 22938 4443 4181 4180 41856 3574 4919 4883 4815 4825 4401 4805 11712; do (curl -sf -o c$i.mp4 https://assets.mixkit.co/videos/$i/$i-1080.mp4 || curl -sf -o c$i.mp4 https://assets.mixkit.co/videos/$i/$i-720.mp4) & done; wait
cd ~; pip install -q --target ~/py faster-whisper >/dev/null 2>&1
ffmpeg -loglevel error -y -i s2/head.mp4 -ac 1 -ar 16000 -f s16le s2/a.raw
cat > w.py <<'PY'
import numpy as np, json
from faster_whisper import WhisperModel
a=np.fromfile('/home/user/s2/a.raw',np.int16).astype(np.float32)/32768
m=WhisperModel('small',device='cpu',compute_type='int8')
segs,_=m.transcribe(a,language='ru',word_timestamps=True)
json.dump([(w.start,w.end,w.word.strip()) for s in segs for w in s.words],open('/home/user/s2/words.json','w'),ensure_ascii=False)
PY
PYTHONPATH=~/py /usr/bin/python3 w.py 2>/dev/null
python3 s2/align.py s2/script02.txt s2/words.json s2/sub.srt
ls ~/stock | wc -l; ls -la ~/s2; head -c 400 s2/sub.srt
