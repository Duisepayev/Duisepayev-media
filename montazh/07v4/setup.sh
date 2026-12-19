set -e; cd ~; mkdir -p s7 stock cv z
cat > s7/render.py <<'PYEOF'
# Ролик 7 «3 профессии, которые подорожают» — стиль «кино». Верх: сток/карточки, низ: ИИ-голова.
# Запуск: LOOK_ID=64df645cf18772d361d2f7b72f9d12a2 HEAD_Y0=... I0=0 I1=400 python3 render-s7.py  (в ~/s7: head.mp4, sub.srt; сток ~/stock/c<id>.mp4)
import subprocess, numpy as np, re, math, os, json
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HOME=os.path.expanduser('~'); W,H,FPS=1080,1920,25
OR=(255,92,57); DK=(13,14,19); WH=(255,255,255)
FD=HOME+'/cv/'
def F(name,size,w):
    ft=ImageFont.truetype(FD+name,size); ft.set_variation_by_axes([w]); return ft
OSW=lambda s,w=700:F('Oswald.ttf',s,w); MS=lambda s,w=800:F('Montserrat.ttf',s,w); MO=lambda s,w=700:F('JBMono.ttf',s,w)
HEAD_GRADE="curves=all='0/0 0.2/0.16 0.5/0.46 0.8/0.76 1/0.9',eq=saturation=1.0,colorbalance=rs=-0.03:bs=0.05:rm=0.02:bm=-0.03:rh=0.02:bh=-0.02"
LOOK_GAINS={
 'fe0bf61b510649a3a5a9e2c6dd61c412':(0.996,0.991,1.013),'ec6fbf0b7672c4ea9b77b4171bff0dd5':(0.886,1.125,1.025),
 '7ea7102dd850ef97e3dc853e1dce1f01':(0.781,1.137,1.239),'dea9a646ca2a570a9c9728006349d418':(0.834,1.138,1.105),
 '64df645cf18772d361d2f7b72f9d12a2':(0.962,1.072,0.974),'23ff8c807ce7ca9a4eb09e8d4d169b00':(1.001,1.079,0.933),
 '3abda4d31a5c54f87a3421171247d9c1':(1.003,1.119,0.906)}
_r,_g,_b=LOOK_GAINS.get(os.environ.get('LOOK_ID',''),(1,1,1))
HEAD_GRADE=f"colorchannelmixer=rr={_r}:gg={_g}:bb={_b},"+HEAD_GRADE
GRADE="eq=contrast=1.12:saturation=0.85:brightness=-0.04,colorbalance=rs=-0.04:bs=0.05:rh=0.05:bh=-0.03"
HY0=int(os.environ.get('HEAD_Y0','490'))  # верх кропа головы (1200 строк)
D=HOME+'/s7/'
def reader(path,w,h,ss=0,vf=''):
    flt=f"scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h}"+(','+vf if vf else '')
    p=subprocess.Popen(['ffmpeg','-loglevel','error','-ss',f'{max(0,ss):.3f}','-i',path,'-vf',flt+f',fps={FPS}','-f','rawvideo','-pix_fmt','rgb24','-'],stdout=subprocess.PIPE)
    last=[np.zeros((h,w,3),np.uint8)]
    def nxt():
        b=p.stdout.read(w*h*3)
        if len(b)==w*h*3: last[0]=np.frombuffer(b,np.uint8).reshape(h,w,3)
        return last[0]
    nxt.p=p
    return nxt
def srt(path):
    out=[]
    for b in open(path,encoding='utf-8').read().strip().split('\n\n'):
        L=b.strip().split('\n')
        if len(L)<3: continue
        def ts(s):
            h,m,r=s.split(':'); s2,ms=r.replace('.',',').split(','); return int(h)*3600+int(m)*60+int(s2)+int(ms)/1000
        a,c=L[1].split(' --> '); out.append((ts(a),ts(c),' '.join(L[2:])))
    return out
SUB=srt(D+'sub.srt'); T=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',D+'head.mp4']).decode())
N=int(T*FPS)
WORDS=[]
for a,c,tx in SUB:
    ws=tx.split(); L=[len(w)+1 for w in ws]; tot=sum(L); acc=0
    for w in ws: WORDS.append((a+(c-a)*acc/tot,re.sub(r'[^\w-]','',w.lower()))); acc+=len(w)+1
def find(word,after=-1):
    for t,w in WORDS:
        if t>after and w==word.lower(): return t
    raise SystemExit('нет слова '+word)
t1=find('запоминай'); t3=find('третье'); t4=find('электромобили'); t5=find('всё',t4)
t6=find('второе'); t7=find('не',t6); t7b=find('рекламу',t7); t8=find('таких',t7b); t9=find('а',t8); t9b=find('людей',t9)
t10=find('потому',t9b); t11=find('тот',t10)-0.12; t11b=find('именно',t11); t12=find('напиши',t11b); t13=find('у',t12)
hb=[0,-1]
SEG=[(0,t1,'head',['40654'],('КАКИЕ 3 ПРОФЕССИИ','ПОДОРОЖАЮТ','ЧЕРЕЗ 5 ЛЕТ?')),
(t1,t3,'full',['42342'],('СОХРАНИ,','ЧТОБЫ НЕ ПОТЕРЯТЬ',None)),
(t3,t4,'rank','23695',(3,'ЭЛЕКТРИКИ')),
(t4,t5,'split',['30219','23282','23215'],'зарядки · дата-центры · нейросети'),
(t5,t6,'full',['51779'],('ВСЁ ДЕРЖИТСЯ НА','ЭЛЕКТРИЧЕСТВЕ',None)),
(t6,t7,'rank','23158',(2,'СПЕЦИАЛИСТЫ ПО ИИ')),
(t7,t7b,'split',['1808','49878'],'не просто картинка — работа нескольких людей'),
(t7b,t8,'tasks','1808',None),
(t8,t9,'full',['41286'],('ТАКИХ БУДУТ ИСКАТЬ','АБСОЛЮТНО ВСЕ',None)),
(t9,t9b,'rank','34476',(1,'КОНТЕНТ-МЕЙКЕРЫ')),
(t9b,t10,'split',['4401','4180','41174'],'телефон · идея · ролик · внимание'),
(t10,t11,'split',['34486','41174','4180'],'внимание одно — в телефоне'),
(t11,t11b,'split',['34477','42308','34486'],'забираешь внимание — есть клиенты'),
(t11b,t12,'head',['40654'],('ИМЕННО ЭТИМ','Я ЗАНИМАЮСЬ','КАЖДЫЙ ДЕНЬ')),
(t12,t13,'cta','41173',None),(t13,T+1,'end','13192',None)]
json.dump(SEG,open(D+'seg.json','w'),ensure_ascii=False,indent=0)
I0=int(os.environ.get('I0','0')); I1=int(os.environ.get('I1',str(10**9)))
head=None
GRAD=np.clip(np.linspace(90,256,820),0,256).astype(np.uint16)[:,None,None]
noise=[np.random.randint(-12,12,(H,W,1),dtype=np.int16) for _ in range(4)]
yy,xx=np.mgrid[0:H,0:W]; VIG=np.clip(1-0.45*(((xx-W/2)/(W*0.8))**2+((yy-H/2)/(H*0.75))**2),0.35,1).astype(np.float32)[...,None]
def ease(x): x=max(0,min(1,x)); return 1-(1-x)**3
def spring(x): return 0 if x<=0 else 1-math.exp(-7*x)*math.cos(10*x)
def ctext(d,y,text,ft,fill,cx=W/2):
    tw=d.textlength(text,font=ft); d.text((cx-tw/2,y),text,font=ft,fill=fill); return tw
def fitf(mk,text,maxw,start):
    s=start; d=ImageDraw.Draw(Image.new('RGB',(1,1)))
    while s>20 and d.textlength(text,font=mk(s))>maxw: s-=4
    return mk(s)
def plate(img,cx,y,text,ft,bg,fg,pad=(30,10),rot=0,r=18,outline=None):
    d=ImageDraw.Draw(img); tw=d.textlength(text,font=ft); bb=ft.getbbox(text); th=bb[3]-bb[1]
    pw,ph=int(tw+2*pad[0]),int(th+2*pad[1]+8)
    p=Image.new('RGBA',(pw,ph),(0,0,0,0)); pd=ImageDraw.Draw(p)
    pd.rounded_rectangle((0,0,pw-1,ph-1),r,fill=bg,outline=outline,width=3 if outline else 0); pd.text((pad[0],pad[1]-bb[1]+4),text,font=ft,fill=fg)
    if rot: p=p.rotate(rot,expand=True,resample=Image.BICUBIC)
    img.paste(p,(int(cx-p.width/2),int(y)),p)
cur=None; curkey=None; SUBCUT=1.2
def SC(seg): return (seg[1]-seg[0])/len(seg[3]) if seg[2]=='nope' else SUBCUT
def clip(seg,lt,w,h,vf=GRADE):
    global cur,curkey
    ids=seg[3] if isinstance(seg[3],list) else [seg[3]]; k=min(int(lt//SC(seg)),len(ids)-1) if seg[2]=='nope' else (int(lt//SUBCUT)%len(ids) if len(ids)>1 else 0)
    key=(seg[0],k,w,h,vf)
    if curkey!=key:
        if cur is not None:
            try: cur.p.kill(); cur.p.wait()
            except Exception: pass
        cur=reader(HOME+f'/stock/c{ids[k]}.mp4',w,h,(lt%SC(seg)) if len(ids)>1 else lt,vf); curkey=key
    return cur()
def zoomcrop(im,z):
    if z<=1.001: return im
    w,h=im.size; cw,ch=int(w/z),int(h/z); return im.crop(((w-cw)//2,(h-ch)//2,(w-cw)//2+cw,(h-ch)//2+ch)).resize((w,h),Image.BILINEAR)
def headpanel(fr):
    crop=Image.fromarray(fr[HY0:HY0+1200]); big=crop.resize((864,960),Image.BILINEAR)
    side=Image.fromarray((np.array(crop.resize((54,60)).resize((W,960),Image.BILINEAR)).astype(np.float32)*0.45).astype(np.uint8))
    side.paste(big,(108,0)); return np.array(side)
IMGS={}
def loadimg(n):
    if n in IMGS: return IMGS[n]
    im=Image.open(D+n).convert('RGB'); im=im.resize((W,int(im.height*W/im.width)),Image.LANCZOS)
    if im.height<H: im=im.resize((int(im.width*H/im.height),H),Image.LANCZOS)
    a=np.array(im); y0=(a.shape[0]-H)//2; x0=(a.shape[1]-W)//2; IMGS[n]=Image.fromarray(a[y0:y0+H,x0:x0+W]); return IMGS[n]
def glowbox(top,box,r=36):
    g=Image.new('RGBA',top.size,(0,0,0,0)); ImageDraw.Draw(g).rounded_rectangle((box[0]-6,box[1]-6,box[2]+6,box[3]+6),r+6,outline=OR+(200,),width=12)
    g=g.filter(ImageFilter.GaussianBlur(18)); top.paste(g,(0,0),g)
def check(d,cx,cy,r,a=255):
    d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=OR+(a,)); d.line([(cx-r*0.45,cy),(cx-r*0.1,cy+r*0.38),(cx+r*0.5,cy-r*0.38)],fill=(255,255,255,a),width=max(3,int(r*0.22)),joint='curve')
def node(top,cx,cy,w,h,t1,t2,k,hl=False):
    if k<=0: return
    sc=0.8+0.2*min(1.05,k); bw,bh=w*sc/2,h*sc/2; d=ImageDraw.Draw(top,'RGBA')
    if hl: glowbox(top,(cx-bw,cy-bh,cx+bw,cy+bh)); d=ImageDraw.Draw(top,'RGBA')
    d.rounded_rectangle((cx-bw,cy-bh,cx+bw,cy+bh),28,fill=(22,24,31,235),outline=OR if hl else (255,140,100),width=4 if hl else 2)
    ft=fitf(OSW,t1,w*sc-50,int(64*sc)); ctext(d,cy-bh*0.62,t1,ft,WH,cx)
    ft2=fitf(MS,t2,w*sc-50,int(36*sc)); ctext(d,cy+bh*0.12,t2,ft2,(255,190,170),cx)
def arrow(d,x0,y0,x1,y1,p):
    if p<=0: return
    xe,ye=x0+(x1-x0)*p,y0+(y1-y0)*p; d.line([(x0,y0),(xe,ye)],fill=OR,width=10)
    ang=math.atan2(ye-y0,xe-x0); s=26
    d.polygon([(xe+s*math.cos(ang),ye+s*math.sin(ang)),(xe+s*math.cos(ang+2.4),ye+s*math.sin(ang+2.4)),(xe+s*math.cos(ang-2.4),ye+s*math.sin(ang-2.4))],fill=OR)
def scheme(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,90,'КТО ПЛАТИТ ЗА КОФЕ?',fitf(OSW,'КТО ПЛАТИТ ЗА КОФЕ?',900,84),WH)
    node(top,W/2,300,620,170,'РЕКЛАМОДАТЕЛЬ','платит за банки',spring(lt/0.5),hl=lt>1.9)
    d=ImageDraw.Draw(top,'RGBA'); arrow(d,W/2,390,W/2,470,ease((lt-0.45)/0.35))
    node(top,W/2,560,620,170,'БАНКА + QR','кофе с его рекламой',spring((lt-0.7)/0.5))
    d=ImageDraw.Draw(top,'RGBA'); arrow(d,W/2,650,W/2,730,ease((lt-1.15)/0.35))
    node(top,W/2,820,620,170,'ЛЮДИ','получают кофе даром',spring((lt-1.4)/0.5))
    if lt>1.9: plate(top,W/2+300,230,'₸ / $',OSW(56),OR,WH,rot=-8,pad=(22,4))
def site(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); k=spring(lt/0.6); sc=0.86+0.14*min(1.05,k)
    cx,cy=W/2,480; hw,hh=430*sc,380*sc; X0,Y0,X1,Y1=cx-hw,cy-hh,cx+hw,cy+hh
    glowbox(top,(X0,Y0,X1,Y1),36); d=ImageDraw.Draw(top,'RGBA')
    d.rounded_rectangle((X0,Y0,X1,Y1),36,fill=(246,244,240,250))
    d.rounded_rectangle((X0,Y0,X1,Y0+80),36,fill=(225,222,216)); d.rectangle((X0,Y0+44,X1,Y0+80),fill=(225,222,216))
    for j,c in enumerate([(255,95,86),(255,189,46),(39,201,63)]): d.ellipse((X0+34+j*40,Y0+28,X0+58+j*40,Y0+52),fill=c)
    d.rounded_rectangle((X0+170,Y0+20,X1-40,Y0+62),20,fill=WH); d.text((X0+195,Y0+26),'кофе-для-брендов.com',font=MS(26,600),fill=(110,110,110))
    d.text((X0+60,Y0+120),'Сколько банок раздать?',font=fitf(MS,'Сколько банок раздать?',X1-X0-120,48),fill=DK)
    p=ease((lt-0.5)/1.6); n=int(round(5000*p/100)*100)
    num=f'{n:,}'.replace(',',' '); ctext(d,Y0+210,num,OSW(150),OR,cx); ctext(d,Y0+390,'банок',MS(36,700),(90,90,90),cx)
    sx0,sx1,sy=X0+70,X1-70,Y0+480; d.rounded_rectangle((sx0,sy,sx1,sy+16),8,fill=(215,212,206)); d.rounded_rectangle((sx0,sy,sx0+(sx1-sx0)*max(p,0.02),sy+16),8,fill=OR)
    kx=sx0+(sx1-sx0)*max(p,0.02); d.ellipse((kx-22,sy-14,kx+22,sy+30),fill=WH,outline=OR,width=5)
    if lt>2.3:
        b=spring((lt-2.3)/0.5); bw=220*min(1.05,0.8+0.2*b); by=Y1-150
        d.rounded_rectangle((cx-bw,by,cx+bw,by+100),26,fill=OR); ctext(d,by+22,'ОПЛАТИТЬ',fitf(OSW,'ОПЛАТИТЬ',2*bw-40,56),WH,cx)
        if lt>2.9:
            c=ease((lt-2.9)/0.3); px,py=cx+120,by+70+40*(1-c); d.polygon([(px,py),(px,py+56),(px+16,py+42),(px+30,py+70),(px+40,py+66),(px+27,py+38),(px+46,py+38)],fill=DK,outline=WH)
        if lt>3.3: plate(top,cx,Y1+10,'ОСТАЛЬНОЕ ДЕЛАЮТ САМИ',MS(40),DK,WH,pad=(26,12),outline=OR)
def win(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,80,'ВЫИГРЫВАЮТ ВСЕ',fitf(OSW,'ВЫИГРЫВАЮТ ВСЕ',900,110),WH)
    rows=[('РЕКЛАМОДАТЕЛЬ','свою аудиторию'),('ЛЮДИ','кофе даром'),('FREEBEAN','выручку')]
    for j,(a,b) in enumerate(rows):
        k=spring((lt-0.3-j*0.9)/0.5)
        if k<=0: continue
        y=280+j*215; x0=110-int(60*(1-min(1,k))); d=ImageDraw.Draw(top,'RGBA')
        d.rounded_rectangle((x0,y,x0+860,y+175),30,fill=(22,24,31,235),outline=(255,140,100),width=2)
        check(d,x0+90,y+88,46)
        d.text((x0+170,y+22),a,font=fitf(OSW,a,640,68),fill=WH); d.text((x0+170,y+108),'→ '+b,font=MS(40,700),fill=(255,190,170))
SEGDUR=[1.0]
def spark(size,col=OR):
    e=Image.new('RGBA',(size,size),(0,0,0,0)); d=ImageDraw.Draw(e); c=size/2
    for k in range(12):
        an=k*math.pi/6+0.13; L=size*(0.46 if k%2==0 else 0.36); w=max(3,int(size*0.075))
        d.line([(c+math.cos(an)*size*0.06,c+math.sin(an)*size*0.06),(c+math.cos(an)*L,c+math.sin(an)*L)],fill=col,width=w)
    return e
def window(top,box,title,k,hl=True):
    if k<=0: return None
    x0,y0,x1,y1=box; s=0.86+0.14*min(1.05,k); cx,cy=(x0+x1)/2,(y0+y1)/2; x0,x1=cx-(cx-x0)*s,cx+(x1-cx)*s; y0,y1=cy-(cy-y0)*s,cy+(y1-cy)*s
    if hl: glowbox(top,(x0,y0,x1,y1))
    d=ImageDraw.Draw(top,'RGBA'); d.rounded_rectangle((x0,y0,x1,y1),30,fill=(22,24,31,240),outline=OR,width=4)
    sp=spark(int(58*s)); top.paste(sp,(int(x0+30),int(y0+24)),sp); d.text((x0+30+70*s,y0+24),title,font=MS(int(46*s),800),fill=WH)
    d.line([(x0+24,y0+100*s),(x1-24,y0+100*s)],fill=(70,72,84),width=2); return (x0,y0,x1,y1,s)
def chat(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,70,'МАЛО КТО ЗНАЕТ',fitf(OSW,'МАЛО КТО ЗНАЕТ',900,110),WH)
    r=window(top,(90,250,990,640),'Claude',spring(lt/0.5))
    if r:
        x0,y0,x1,y1,s=r; d=ImageDraw.Draw(top,'RGBA'); txt='Подключи аналитику\nрилсов'; n=int(len(txt)*ease((lt-0.4)/1.0)); y=y0+130
        for ln in txt[:n].split('\n'): d.text((x0+40,y),ln,font=MO(int(54*s)),fill=WH); y+=72*s
        if lt<1.6 and (lt*3)%1<0.6: d.rectangle((x0+40+d.textlength(txt[:n].split('\n')[-1],font=MO(int(54*s)))+6,y-72*s+6,x0+40+d.textlength(txt[:n].split('\n')[-1],font=MO(int(54*s)))+14,y-12),fill=OR)
    if lt>1.5:
        k=spring((lt-1.5)/0.4); s=0.8+0.2*min(1.05,k); cx,cy=W/2,760; bw,bh=400*s,56*s
        d=ImageDraw.Draw(top,'RGBA'); d.rounded_rectangle((cx-bw,cy-bh,cx+bw,cy+bh),bh,fill=(20,60,36,240),outline=(80,210,120),width=4)
        d.ellipse((cx-bw+30,cy-16,cx-bw+62,cy+16),fill=(80,210,120)); ft=fitf(MS,'АНАЛИТИКА РИЛСОВ: ПОДКЛЮЧЕНО',2*bw-120,int(38*s)); d.text((cx-bw+84,cy-ft.size*0.62),'АНАЛИТИКА РИЛСОВ: ПОДКЛЮЧЕНО',font=ft,fill=WH)
def report(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,60,'ПОЛНЫЙ РАЗБОР',fitf(OSW,'ПОЛНЫЙ РАЗБОР',900,110),WH)
    rows=[('ХУК','первые 2 секунды'),('СТРУКТУРА','как построен ролик'),('МОНТАЖ','кадры и темп'),('ПОЧЕМУ ЗАЛЕТЕЛ','что зацепило людей')]
    st=max(0.35,(SEGDUR[0]-0.8)/4)
    for j,(a,b) in enumerate(rows):
        k=spring((lt-0.2-j*st)/0.45)
        if k<=0: continue
        y=220+j*180; x0=110-int(60*(1-min(1,k))); d=ImageDraw.Draw(top,'RGBA')
        d.rounded_rectangle((x0,y,x0+860,y+155),28,fill=(22,24,31,235),outline=(255,140,100),width=2)
        check(d,x0+80,y+78,42); d.text((x0+150,y+14),a,font=fitf(OSW,a,660,64),fill=WH); d.text((x0+150,y+92),b,font=MS(36,700),fill=(255,190,170))
THS=[('ГАРАЖИ-КЛУБ\nДЛЯ МУЖЧИН','754K'),('EGC ВМЕСТО\nБЛОГЕРОВ','808K'),('ВИРУСНЫЕ\nССЫЛКИ','4M'),('КОФЕ ДАРОМ\nЗА РЕКЛАМУ','355K'),('3 ПРОФЕССИИ\nБУДУЩЕГО','811K'),('КУРИЦА ГРИЛЬ\nФАСТ-КЭЖУАЛ','349K')]
TH=[]
def thumbs():
    """карточки роликов без кадров блогеров: тема + просмотры"""
    if TH: return TH
    for j,(topic,v) in enumerate(THS):
        w,h=230,350; e=Image.new('RGBA',(w+12,h+12),(0,0,0,0)); d=ImageDraw.Draw(e)
        d.rounded_rectangle((0,0,w+11,h+11),26,fill=OR)
        g=Image.new('RGB',(w,h)); ga=np.zeros((h,w,3),np.uint8); yy=np.linspace(0,1,h)[:,None]
        c0=np.array([44,46,58]); c1=np.array([18,19,26]); ga[:]=(c0*(1-yy)+c1*yy)[:,None,:].astype(np.uint8); g=Image.fromarray(ga)
        m=Image.new('L',(w,h),0); ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),22,fill=255); e.paste(g,(6,6),m); d=ImageDraw.Draw(e)
        cx=6+w/2; d.ellipse((cx-44,48,cx+44,136),fill=(255,92,57,60),outline=OR,width=4); d.polygon([(cx-14,70),(cx-14,114),(cx+22,92)],fill=WH)
        y=165
        for ln in topic.split('\n'):
            ft=fitf(OSW,ln,w-30,40); tw=d.textlength(ln,font=ft); d.text((cx-tw/2,y),ln,font=ft,fill=WH); y+=48
        tw=d.textlength(v,font=MS(34,900)); bx=cx-(tw+64)/2; d.rounded_rectangle((bx,h-58,bx+tw+64,h-8),20,fill=OR)
        d.polygon([(bx+16,h-46),(bx+16,h-20),(bx+38,h-33)],fill=WH); d.text((bx+46,h-56),v,font=MS(34,900),fill=WH)
        TH.append(e)
    return TH
def grid(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,50,'ЧТО ЗАЛЕТЕЛО В НИШЕ',fitf(OSW,'ЧТО ЗАЛЕТЕЛО В НИШЕ',920,100),WH)
    for j,e in enumerate(thumbs()):
        k=spring((lt-j*0.16)/0.45)
        if k<=0.02: continue
        s=0.6+0.4*min(1.05,k); el=e.resize((int(e.width*s),int(e.height*s))).rotate([-4,3,-2,4,-3,2][j],expand=True,resample=Image.BICUBIC)
        cx=220+(j%3)*320; cy=390+(j//3)*375; top.paste(el,(int(cx-el.width/2),int(cy-el.height/2)),el)
def script(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,50,'СЦЕНАРИЙ ПОД ТВОЙ БИЗНЕС',fitf(OSW,'СЦЕНАРИЙ ПОД ТВОЙ БИЗНЕС',920,100),WH)
    r=window(top,(60,190,1020,780),'Claude · сценарий',spring(lt/0.5))
    if r:
        x0,y0,x1,y1,s=r; d=ImageDraw.Draw(top,'RGBA'); mid=x0+(x1-x0)*0.56
        d.text((x0+36,y0+118*s),'ФРАЗА',font=MS(int(30*s),900),fill=(150,152,165)); d.text((mid+24,y0+118*s),'КАДР',font=MS(int(30*s),900),fill=(150,152,165))
        rows=[('UGC умер. Да здравствует EGC.','плашка-заголовок'),('EGC — контент сотрудников','карточка UGC → EGC'),('Дай сотрудникам снимать','01 / 03, телефон')]
        for j,(a,b) in enumerate(rows):
            stt=0.4+j*0.5
            if lt<stt: continue
            y=y0+(175+j*120)*s; n=ease((lt-stt)/0.45); d.line([(x0+24,y-14),(x1-24,y-14)],fill=(60,62,74),width=2)
            for q,txt in enumerate([a,b]):
                t=txt[:int(len(txt)*n)]; xx=x0+36 if q==0 else mid+24; ww=(mid-x0-60) if q==0 else (x1-mid-50); ft=MS(int(36*s),700); yy=y; line=''
                for w_ in t.split(' '):
                    if d.textlength(line+w_,font=ft)>ww: d.text((xx,yy),line,font=ft,fill=WH if q==0 else (255,190,170)); yy+=44*s; line=''
                    line+=w_+' '
                d.text((xx,yy),line,font=ft,fill=WH if q==0 else (255,190,170))
    if lt>SEGDUR[0]*0.55:
        k=spring((lt-SEGDUR[0]*0.55)/0.45); plate(top,W/2,820+int(30*(1-min(1,k))),'НЕ КОПИЯ — СВОЯ ВЕРСИЯ',MS(50),OR,WH,rot=-2)
CURSEG=[None]
def rank(top,lt):
    n,title=CURSEG[0][4]; d=ImageDraw.Draw(top,'RGBA')
    k=spring(lt/0.45); ctext(d,40,f'{n} МЕСТО',OSW(int(120*min(1,0.6+0.4*k))),WH)
    if lt>0.25:
        k2=spring((lt-0.25)/0.5); plate(top,W/2,215+int(30*(1-min(1,k2))),title,fitf(OSW,title,900,96),OR,WH,rot=-2,pad=(36,4))
    bars={2:(250,300),1:(540,400),3:(830,220)}; base=900
    for m,(cx,hh) in bars.items():
        g=ease((lt-0.15-0.12*m)/0.5)
        if g<=0: continue
        h=int(hh*g); hl=(m==n); d=ImageDraw.Draw(top,'RGBA')
        if hl: glowbox(top,(cx-120,base-h,cx+120,base),24); d=ImageDraw.Draw(top,'RGBA')
        d.rounded_rectangle((cx-120,base-h,cx+120,base),24,fill=OR+(245,) if hl else (22,24,31,225),outline=OR if hl else (255,140,100),width=3)
        if h>110: ctext(d,base-h+14,str(m),OSW(96 if hl else 72),WH if hl else (200,200,210),cx)
def tasks(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,50,'ВМЕСТО НЕСКОЛЬКИХ ЛЮДЕЙ',fitf(OSW,'ВМЕСТО НЕСКОЛЬКИХ ЛЮДЕЙ',940,100),WH)
    r=window(top,(90,200,990,860),'ИИ-помощник',spring(lt/0.5))
    if not r: return
    x0,y0,x1,y1,s=r; rows=[('РЕКЛАМА И КОНТЕНТ','без студии и команды'),('САЙТ И АВТОМАТИЗАЦИЯ','бизнес работает сам'),('НЕЙРОБЛОГЕР','ведёт соцсети за тебя')]
    st=max(0.4,(SEGDUR[0]-1.0)/3.2)
    for j,(a,b) in enumerate(rows):
        k=spring((lt-0.45-j*st)/0.45)
        if k<=0: continue
        y=y0+(130+j*175)*s; d=ImageDraw.Draw(top,'RGBA'); xo=int(40*(1-min(1,k)))
        check(d,x0+80+xo,y+62*s,40); d.text((x0+150+xo,y),a,font=fitf(OSW,a,(x1-x0)-200,int(64*s)),fill=WH); d.text((x0+150+xo,y+80*s),b,font=MS(int(36*s),700),fill=(255,190,170))
CARDS={'chat':chat,'report':report,'grid':grid,'script':script,'rank':rank,'tasks':tasks}
def segat(t):
    sg=[s for s in SEG if s[0]<=t<s[1]] or [SEG[-1]]; return sg[0]
cuts=[]; pops=[]; prev=None; prevsub=None
for i in range(N):
    t=i/FPS; seg=segat(t); lt=t-seg[0]; mode=seg[2]
    sub=(seg[0],int(lt//SC(seg))) if isinstance(seg[3],list) and len(seg[3])>1 else seg[0]
    if sub!=prevsub:
        cuts.append(round(t,2)); prevsub=sub
        if mode=='nope': pops.append(round(t+SC(seg)*0.45,2))
    if seg is not prev:
        if mode in CARDS or mode=='img': pops.append(round(t+0.05,2))
        if mode=='report': pops+=[round(t+0.2+j*max(0.35,(seg[1]-seg[0]-0.8)/4),2) for j in range(1,4)]
        if mode=='grid': pops+=[round(t+j*0.16+0.05,2) for j in range(1,6)]
        if mode=='chat': pops.append(round(t+1.5,2))
        if mode=='script': pops.append(round(t+(seg[1]-seg[0])*0.55,2))
        if mode=='rank': pops.append(round(t+0.25,2))
        if mode=='tasks': pops+=[round(t+0.45+j*max(0.4,(seg[1]-seg[0]-1.0)/3.2),2) for j in range(3)]
        prev=seg
json.dump({'cuts':cuts,'pops':pops,'T':T},open(D+'events.json','w'))
I1=min(I1,N); head=reader(D+'head.mp4',W,H,I0/FPS,HEAD_GRADE)
proc=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','20','-pix_fmt','yuv420p',D+f'part{I0}.mp4'],stdin=subprocess.PIPE)
for i in range(I0,I1):
    t=i/FPS; hf=head(); seg=segat(t); lt=t-seg[0]; mode=seg[2]
    if mode=='head':
        k=spring(lt/0.5); z=1.0+0.035*lt/max(0.5,seg[1]-seg[0]) if seg[0]==0 else 1.12
        img=zoomcrop(Image.fromarray(hf),z)
        a_=np.array(img); a_[:820]=(a_[:820].astype(np.uint16)*GRAD[:820]//256).astype(np.uint8); img=Image.fromarray(a_); d=ImageDraw.Draw(img)
        l1,l2,l3=seg[4]; s_=min(1,0.6+0.4*k)
        ctext(d,150,l1,fitf(OSW,l1,960,int(120*s_)),WH)
        if lt>0.15 or seg[0]==0: ctext(d,300,l2,fitf(OSW,l2,1000,int(190*s_)),OR)
        if lt>0.3 or seg[0]==0: ctext(d,520,l3,fitf(OSW,l3,960,int(120*s_)),WH)
    elif mode in('full','cta','img','nope'):
        if mode=='img': img=zoomcrop(loadimg(seg[3]),1.0+0.12*ease(lt/(seg[1]-seg[0])))
        else: ll=lt%SC(seg); img=zoomcrop(Image.fromarray(clip(seg,lt,W,H)),1.0+0.06*(1-ease(ll/0.35))+0.02*ll)
        img=Image.fromarray((np.array(img.convert('RGB')).astype(np.float32)*(0.62 if mode in('full','nope') else 0.55 if mode=='cta' else 0.85)).astype(np.uint8)); d=ImageDraw.Draw(img)
        if mode=='full':
            l1,l2,pl=seg[4]; k=spring(lt/0.5) if seg[0]>0 or lt<0.1 else spring(t/0.5)
            if seg[0]==hb[1]: k=1
            s=min(1,0.6+0.4*k); ctext(d,600,l1,fitf(OSW,l1,980,int(150*s)),WH); ctext(d,770,l2,fitf(OSW,l2,1000,int(220*s)),OR)
            if pl: k2=spring(lt/0.5); plate(img,W/2,1060-int(30*(1-min(1,k2))),pl,fitf(MS,pl,880,70),OR,WH,rot=-2)
        elif mode=='nope':
            sc=SC(seg); j=min(len(seg[3])-1,int(lt//sc)); ll=lt-j*sc; tx=seg[4][j]; k=spring(ll/0.35)
            ft=fitf(OSW,tx,880,int(170*min(1,0.6+0.4*k))); tw=ctext(d,700,tx,ft,WH)
            p=ease((ll-sc*0.45)/0.18)
            if p>0: d.line([(W/2-tw/2-30,820),(W/2-tw/2-30+(tw+60)*p,760)],fill=(235,45,45),width=22)
            plate(img,W/2,470,seg[5],MS(54),DK,WH,pad=(28,12),outline=OR)
        elif mode=='img':
            l1,l2=seg[4]; k=spring(lt/0.5); plate(img,W/2,300-int(40*(1-min(1,k))),l1,OSW(110),OR,WH,rot=-2,pad=(36,4))
            if lt>0.5: plate(img,W/2,470,l2,MS(54),DK,WH,pad=(28,12),outline=OR)
        else:
            k=spring(lt/0.5); ctext(d,500,'ПИШИ В КОММЕНТАРИЯХ',fitf(OSW,'ПИШИ В КОММЕНТАРИЯХ',980,int(120*min(1,0.6+0.4*k))),WH)
            if lt>0.3: k2=spring((lt-0.3)/0.5); plate(img,W/2,690+int(30*(1-min(1,k2))),'КОМАНДЫ',fitf(OSW,'КОМАНДЫ',820,200),OR,WH,rot=-3,pad=(60,0))
            if lt>0.9: plate(img,W/2,1060,'ПРИШЛЮ ЗАПРОСЫ ДЛЯ СТАРТА',fitf(MS,'ПРИШЛЮ ЗАПРОСЫ ДЛЯ СТАРТА',900,48),DK,WH,pad=(28,12),outline=OR)
    else:
        if mode in('split','end'):
            ll=lt%SUBCUT if isinstance(seg[3],list) else lt
            top=zoomcrop(Image.fromarray(clip(seg,lt,W,960)),1.0+0.05*(1-ease(ll/0.35))+0.015*ll)
        else:
            top=Image.fromarray(clip(seg,lt,W,960,GRADE+',boxblur=18:2,eq=brightness=-0.22'))
            SEGDUR[0]=seg[1]-seg[0]; CURSEG[0]=seg; CARDS[mode](top,lt)
        top=top.convert('RGB')
        if mode=='end':
            top=Image.fromarray((np.array(top).astype(np.float32)*0.6).astype(np.uint8)); dd=ImageDraw.Draw(top)
            k=spring(lt/0.5); ctext(dd,300,'У МЕНЯ ПРО БИЗНЕС',OSW(int(110*min(1,0.6+0.4*k))),WH)
            if lt>0.3: plate(top,W/2,470,'ПОДПИШИСЬ',OSW(120),OR,WH,rot=-2,pad=(40,6))
        base=np.zeros((H,W,3),np.uint8); base[:960]=np.array(top); base[960:]=headpanel(hf)
        img=Image.fromarray(base); d=ImageDraw.Draw(img); d.rectangle((0,956,W,964),fill=OR)
        if mode=='split': plate(img,W/2,915,seg[4].upper(),fitf(MS,seg[4].upper(),900,34),DK,WH,pad=(26,12),outline=OR)
    d=ImageDraw.Draw(img)
    s=[x for x in SUB if x[0]<=t<x[1]+0.05]
    if s and mode!='cta':
        a0,a1,tx=s[0]; words=tx.split(); L=[len(w)+1 for w in words]; tot=sum(L); acc=0; act=0
        for j,l in enumerate(L):
            if (t-a0)/(a1-a0+1e-6)*tot>=acc: act=j
            acc+=l
        ft=MS(52,900); y=1690 if mode not in('full','img','nope','head') else 1500; parts=[(w.upper(),OR if j==act else WH) for j,w in enumerate(words)]
        tw=sum(d.textlength(p[0]+' ',font=ft) for p in parts)
        if tw>1000: ft=MS(int(52*1000/tw),900); tw=sum(d.textlength(p[0]+' ',font=ft) for p in parts)
        d.rounded_rectangle((W/2-tw/2-26,y-14,W/2+tw/2+14,y+76),20,fill=(13,14,19)); x=W/2-tw/2
        for p,c in parts: d.text((x,y),p,font=ft,fill=c); x+=d.textlength(p+' ',font=ft)
    a=np.array(img).astype(np.float32)*VIG
    a=np.clip(a.astype(np.int16)+noise[i%4],0,255).astype(np.uint8)
    assert a.shape==(H,W,3)
    if t>T-0.3: a=(a*max(0,(T-t)/0.3)).astype(np.uint8)
    proc.stdin.write(a.tobytes())
    if i%100==0: print('кадр',i,'/',I1,flush=True)
proc.stdin.close(); proc.wait()
print('часть ok',I0,I1)
PYEOF
cat > s7/mksrt.py <<'PYEOF'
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
PYEOF
cat > s7/words.json <<'PYEOF'
[["На", 5.0], ["третье", 5.52], ["место", 6.04], ["я", 6.26], ["бы", 6.44], ["точно", 6.54], ["поставил", 6.76], ["электриков,", 7.22], ["потому", 8.2], ["что", 8.38], ["весь", 8.56], ["мир", 8.7], ["скоро", 8.92], ["будет", 9.2], ["держаться", 9.44], ["на", 9.84], ["электричестве.", 10.02], ["Электромобили,", 11.16], ["зарядки,", 11.92], ["наши", 12.54], ["ноутбуки", 12.68], ["и", 13.16], ["телефоны,", 13.34], ["целые", 13.96], ["дата", 14.18], ["центры,", 14.36], ["на", 14.88], ["которых", 15.0], ["работают", 15.2], ["нейросети.", 15.7], ["Всё", 16.8], ["держится", 16.94], ["на", 17.26], ["электричестве", 17.42], ["и", 18.0], ["хорошие", 18.2], ["электрики", 18.54], ["без", 18.94], ["работы", 19.12], ["точно", 19.38], ["не", 19.72], ["останутся.", 19.92], ["На", 20.6], ["второе", 20.72], ["место", 20.96], ["я", 21.22], ["поставлю", 21.36], ["людей,", 21.76], ["которые", 22.18], ["уже", 22.4], ["умеют", 22.8], ["работать", 23.12], ["с", 23.44], ["нейросетями.", 23.64], ["Не", 24.64], ["просто", 24.8], ["спросить", 25.0], ["что-то", 25.42], ["у", 25.68], ["ChatGPT", 25.8], ["или", 26.36], ["сделать", 26.66], ["картинку,", 26.92], ["а", 27.76], ["реально", 27.86], ["заменить", 28.12], ["работу", 28.46], ["нескольких", 28.82], ["человек.", 29.32], ["Сделать", 29.92], ["рекламу,", 30.38], ["контент,", 31.16], ["сайт,", 31.8], ["автоматизировать", 32.26], ["бизнес,", 32.88], ["сделать", 33.5], ["нейроблогера,", 33.74], ["который", 34.5], ["будет", 34.68], ["вести", 34.96], ["соцсети", 35.2], ["за", 35.68], ["тебя.", 35.94], ["Таких", 36.6], ["специалистов", 36.84], ["через", 37.48], ["пять", 37.66], ["лет", 37.88], ["будут", 38.08], ["искать", 38.46], ["абсолютно", 38.82], ["все.", 39.24], ["А", 40.06], ["на", 40.2], ["первое", 40.28], ["место", 40.52], ["я", 40.76], ["поставлю", 41.0], ["контент-мейкеров.", 41.4], ["Людей,", 42.5], ["которые", 42.76], ["умеют", 42.92], ["взять", 43.3], ["телефон,", 43.46], ["придумать", 44.06], ["идею,", 44.44], ["снять", 44.94], ["ролик", 45.1], ["и", 45.52], ["привлечь", 45.66], ["внимание", 45.96], ["тысяч", 46.3], ["людей.", 46.76], ["Потому", 47.54], ["что", 47.7], ["бизнесов", 47.92], ["и", 48.34], ["товаров", 48.46], ["становится", 48.68], ["всё", 49.1], ["больше,", 49.28], ["а", 49.8], ["внимание", 49.88], ["людей", 50.08], ["одно,", 50.5], ["и", 50.86], ["оно", 51.22], ["в", 51.34], ["телефоне.", 51.44], ["И", 52.24], ["тот,", 52.36], ["кто", 52.54], ["умеет", 52.66], ["это", 52.96], ["внимание", 53.08], ["забирать,", 53.32], ["без", 54.06], ["клиентов", 54.2], ["не", 54.5], ["останется.", 54.68], ["Именно", 55.34], ["этим", 55.62], ["я", 55.86], ["и", 56.08], ["занимаюсь", 56.16], ["каждый", 56.54], ["день.", 56.78], ["Напиши", 57.54], ["в", 57.84], ["комментариях", 57.9], ["«команды»,", 58.34], ["пришлю", 58.92], ["запросы,", 59.16], ["с", 59.6], ["которых", 59.7], ["стоит", 59.9], ["начать.", 60.16], ["У", 60.74], ["меня", 60.78], ["про", 60.9], ["бизнес.", 61.06], ["Подпишись.", 61.68]]
PYEOF
cd ~/z; curl -sL -o s7.zip "https://resource2.heygen.ai/document/927e25e53964404ea17e2868859627f6/original.zip"; curl -sL -o sfx.zip "https://resource2.heygen.ai/document/500b4cd1bf7b42a38e952f099d27140e/original.zip"
unzip -oq s7.zip -d s7x; unzip -oq sfx.zip -d sfxx; cp s7x/music.mp3 ~/s7/; cp s7x/mix-s7.py ~/s7/; cp -r sfxx/sfx ~/s7/
cd ~/s7; curl -sL -o head.mp4 "https://files2.heygen.ai/aws_pacific/avatar_tmp/7b6a77af2783411bb8504d32eb3d4e98/89342e186c626924844713e50ded1b3a.mp4?Expires=1798329600&Signature=Ct8aheboeL6Mic0X6gNPMK-5tACdbVrXDmnq8zvhanksaDdy~D2IUJMAB2jhH9yD1fI4jII8KO04j5pkP73gz0oTkXr9RituUKtmjZ2YnhT3-vyED0cwTukUPxN5gAF1XWrdCpk2ZhtnoFBpl8gIRzp78dYNyoG0ZVxh9ySAR7Xgr83T5g777ac1ZBy8OWS40aSv1-56mfLO~J92Pym~iAlje1OcLEI8w557LOcbvIpTOLUrfLltLlJQSTTOlxdtEfKreVObqaOfBKfu19kcCbecJTclQ7FF-nN3wG1YsC0B4FZxZIeAGpYV-XRnSTtdfNgyy7CKKYz9PyGG1ZNcyA__&Key-Pair-Id=K3H8X2ML80PLF9"
cd ~/cv; curl -sL -o Oswald.ttf https://github.com/google/fonts/raw/main/ofl/oswald/Oswald%5Bwght%5D.ttf; curl -sL -o Montserrat.ttf https://github.com/google/fonts/raw/main/ofl/montserrat/Montserrat%5Bwght%5D.ttf; curl -sL -o JBMono.ttf https://github.com/google/fonts/raw/main/ofl/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf
cd ~/stock; for id in 42342 23695 30219 23282 23215 51779 23158 1808 49878 41286 34476 4401 4180 41174 34486 34477 42308 41173 13192 40654; do (curl -sfL -o c$id.mp4 https://assets.mixkit.co/videos/$id/$id-1080.mp4 || curl -sfL -o c$id.mp4 https://assets.mixkit.co/videos/$id/$id-720.mp4) & done; wait
cd ~; pip install -q --target ~/py faster-whisper >/dev/null 2>&1
ffmpeg -loglevel error -y -i s7/head.mp4 -t 5.5 -ac 1 -ar 16000 -f s16le s7/a0.raw
cat > w2.py <<'PYEOF'
import numpy as np, json
from faster_whisper import WhisperModel
a=np.fromfile('/home/user/s7/a0.raw',np.int16).astype(np.float32)/32768
m=WhisperModel('small',device='cpu',compute_type='int8')
segs,_=m.transcribe(a,language='ru',word_timestamps=True)
W=[(w.start,w.end,w.word.strip()) for s in segs for w in s.words]
json.dump(W,open('/home/user/s7/words0.json','w'),ensure_ascii=False); print(W)
PYEOF
PYTHONPATH=~/py /usr/bin/python3 w2.py 2>/dev/null
python3 s7/mksrt.py; head -c 600 s7/sub.srt; nproc; ls ~/stock | wc -l; ls -la ~/s7
