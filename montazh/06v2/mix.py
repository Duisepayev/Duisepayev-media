# Ролик 6: склейка частей, голос loudnorm, музыка nightfall (Pixabay), звуки из ~/s5/sfx
import json,subprocess,os
D=os.path.expanduser('~/s6/'); e=json.load(open(D+'events.json')); T=e['T']
subprocess.run('cd '+D+' && ls part*.mp4 | sort -t t -k2 -n | sed "s/^/file /" > parts.txt && ffmpeg -loglevel error -y -f concat -i parts.txt -c copy video.mp4',shell=True,check=True)
inp=['-i',D+'video.mp4','-i',D+'head.mp4','-i',D+'music.mp3']
flt=['[1:a]loudnorm=I=-14:TP=-1.5[v]',f'[2:a]atrim=0:{T},volume=0.12,afade=t=out:st={T-1.2}:d=1.2[m]']; mix=['[v]','[m]']; k=3
cc=[];[cc.append(c) for c in e['cuts'] if c>0 and (not cc or c-cc[-1]>0.35)]
ev=[(c,'whoosh-fast.wav',0.45) for c in cc]+[(p,'pop.wav',0.6) for p in e['pops']]+[(0,'riser.wav',0.35)]
for t,f,vol in ev:
    inp+=['-i',D+'sfx/'+f]; d=int(max(0,t-0.08)*1000); flt.append(f'[{k}:a]adelay={d}|{d},volume={vol}[s{k}]'); mix.append(f'[s{k}]'); k+=1
flt.append(''.join(mix)+f'amix=inputs={len(mix)}:normalize=0,alimiter=limit=0.95[a]')
subprocess.run(['ffmpeg','-loglevel','error','-y',*inp,'-filter_complex',';'.join(flt),'-map','0:v','-map','[a]','-c:v','libx264','-preset','medium','-crf','23','-maxrate','8M','-bufsize','16M','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-shortest',D+'final.mp4'],check=True)
print('mix ok')
