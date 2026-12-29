# вырезает фразу «И простая каша…» и ускоряет речь на 6%
import json,subprocess
W=json.load(open('words0.json')); g=lambda s,a=0: next(w for w in W if w[0]>=a and w[2].lower().startswith(s))
c=g('коллаб'); u=g('урок',c[1]); a=c[1]+0.12; b=u[0]-0.1; S=1.06
f=f"[0:v]trim=0:{a},setpts=PTS-STARTPTS[v0];[0:v]trim=start={b},setpts=PTS-STARTPTS[v1];[0:a]atrim=0:{a},asetpts=PTS-STARTPTS,afade=t=out:st={a-0.04}:d=0.04[a0];[0:a]atrim=start={b},asetpts=PTS-STARTPTS,afade=t=in:d=0.03[a1];[v0][a0][v1][a1]concat=n=2:v=1:a=1[v][x];[v]setpts=PTS/{S},fps=25[vo];[x]atempo={S}[ao]"
print('cut',a,b); subprocess.run(['ffmpeg','-loglevel','error','-y','-i','head.mp4','-filter_complex',f,'-map','[vo]','-map','[ao]','-c:v','libx264','-crf','16','-preset','veryfast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','headc.mp4'],check=True)
