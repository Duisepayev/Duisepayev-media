# строит sub.srt: хук (по words0.json) + остальное (words.json); фразы ≤3 слов, разрыв на пунктуации
import json,sys
D='/home/user/s7/'
W=json.load(open(D+'words.json'))
H0=json.load(open(D+'words0.json'))  # [(start,end,word)]
hook='Какие три профессии через пять лет будут стоить намного дороже? Запоминай, а ещё лучше сохрани это видео.'.split()
# раскладываем слова хука по таймингам whisper (по количеству; если не совпало — равномерно по 0..5.0)
if len(H0)==len(hook): ht=[w[0] for w in H0]
else:
    st=H0[0][0] if H0 else 0.1; en=H0[-1][1] if H0 else 4.9
    L=[len(w)+1 for w in hook]; tot=sum(L); acc=0; ht=[]
    for l in L: ht.append(st+(en-st)*acc/tot); acc+=l
ALL=list(zip(hook,ht))+[(w,t) for w,t in W]
ends=[ALL[i+1][1] for i in range(len(ALL)-1)]+[62.1]
cues=[];cur=[]
for i,(w,t) in enumerate(ALL):
    cur.append(i)
    gap=ends[i]-t
    if len(cur)>=3 or w[-1] in '.,?!»' or i==len(ALL)-1:
        cues.append(cur);cur=[]
def ts(x):
    h=int(x//3600);m=int(x%3600//60);s=x%60;return f'{h:02d}:{m:02d}:{int(s):02d},{int(round((s%1)*1000)):03d}'
out=[]
for k,c in enumerate(cues):
    a=ALL[c[0]][1]; b=min(ends[c[-1]], ALL[c[-1]][1]+0.9)
    out.append(f'{k+1}\n{ts(a)} --> {ts(b)}\n'+' '.join(ALL[j][0] for j in c)+'\n')
open(D+'sub.srt','w').write('\n'.join(out)); print(len(cues),'cues; hook times',[round(x,2) for x in ht])
