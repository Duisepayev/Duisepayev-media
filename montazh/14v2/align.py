# whisper-слова + точный текст сценария -> sub.srt (фразы <=3 слов, разрыв на пунктуации)
# usage: python3 align.py script.txt words.json out.srt
import json,sys,re,difflib
S=open(sys.argv[1],encoding='utf-8').read().split(); W=json.load(open(sys.argv[2]))  # [[start,end,word]]
n=lambda w: re.sub(r'[^\wё]','',w.lower().replace('ё','е'))
sm=difflib.SequenceMatcher(None,[n(w) for w in S],[n(w[2]) for w in W],autojunk=False)
st=[None]*len(S); en=[None]*len(S)
for a,b,k in sm.get_matching_blocks():
    for j in range(k): st[a+j]=W[b+j][0]; en[a+j]=W[b+j][1]
# интерполяция пропусков
known=[i for i in range(len(S)) if st[i] is not None]
T=W[-1][1]
for i in range(len(S)):
    if st[i] is None:
        p=max([k for k in known if k<i],default=None); q=min([k for k in known if k>i],default=None)
        t0=en[p] if p is not None else 0.0; t1=st[q] if q is not None else T
        cnt=(q if q is not None else len(S))-(p if p is not None else -1)-1; pos=i-(p if p is not None else -1)
        st[i]=t0+(t1-t0)*(pos-1)/cnt; en[i]=t0+(t1-t0)*pos/cnt
print('matched',len(known),'of',len(S))
cues=[];cur=[]
for i,w in enumerate(S):
    cur.append(i)
    if len(cur)>=3 or w[-1] in '.,?!»:—' or i==len(S)-1: cues.append(cur);cur=[]
def ts(x): return f'{int(x//3600):02d}:{int(x%3600//60):02d}:{int(x%60):02d},{int(round((x%1)*1000))%1000:03d}'
out=[]
for k,c in enumerate(cues):
    a=st[c[0]]; b=st[cues[k+1][0]] if k+1<len(cues) else en[c[-1]]+0.3
    b=min(b,en[c[-1]]+0.9)
    out.append(f'{k+1}\n{ts(a)} --> {ts(b)}\n'+' '.join(S[j] for j in c if S[j]!='—')+'\n')
open(sys.argv[3],'w').write('\n'.join(out))
