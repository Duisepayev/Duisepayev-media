# вырезает «Ни фабрики… из Европы» и «Мужчина хочет… именно это», ускоряет речь на 6%
import json,subprocess
W=json.load(open('words0.json')); ix=lambda s,a=0: next(i for i,w in enumerate(W) if i>=a and w[2].lower().startswith(s))
m=ix('москв'); v=lambda i: max(j for j in range(i) if W[j][2].lower()=='в'); y=v(ix('начинает',m)); z=ix('занимал',y); q=v(ix('компани',z)); S=1.06
K=[(0,W[m][1]+0.1),(W[y][0]-0.08,W[z][1]+0.12),(W[q][0]-0.08,None)]; print('keep',K)
f='';p=''
for j,(a,b) in enumerate(K):
    e=f':end={b}' if b else ''
    fo=f',afade=t=out:st={b-a-0.04}:d=0.04' if b else ''
    f+=f"[0:v]trim=start={a}{e},setpts=PTS-STARTPTS[v{j}];[0:a]atrim=start={a}{e},asetpts=PTS-STARTPTS,afade=t=in:d=0.02{fo}[a{j}];"; p+=f'[v{j}][a{j}]'
f+=p+f"concat=n=3:v=1:a=1[v][x];[v]setpts=PTS/{S},fps=25[vo];[x]atempo={S}[ao]"
subprocess.run(['ffmpeg','-loglevel','error','-y','-i','head.mp4','-filter_complex',f,'-map','[vo]','-map','[ao]','-c:v','libx264','-crf','16','-preset','veryfast','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','headc.mp4'],check=True)
