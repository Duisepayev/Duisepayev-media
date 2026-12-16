# Ролик 2 «Кофе даром» — стиль «кино». Верх: сток/графика, низ: ИИ-голова. Запуск: LOOK_ID=... python3 render-s2.py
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
D=HOME+'/s3/'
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
tA=find('честно'); tB=find('уверен',tA)-0.15; tC=find('компания',tB)-0.3; tD=find('по',tC); tE=find('бизнес-модель',tD)
tF=find('только',tE); tG=find('это',tF); tH=find('любое',tG); tI=find('можно',tH); tJ=find('а',tI); tK=find('по',tJ)
tL=find('я',tK); tM=find('нашёл',tL); tN=find('пиши',tM); tO=find('у',tN)
hook_end=tA; hb=[0,hook_end*0.5,hook_end]
SEG=[(hb[0],hb[1],'full','2168',('ИДЕЯ, КОТОРУЮ СТОИТ','УКРАСТЬ',None)),(hb[1],hb[2],'full','4645',('ИДЕЯ, КОТОРУЮ СТОИТ','УКРАСТЬ','ИЗ США')),
(tA,tB,'split',['35540','52427'],'такое только в Америке?'),
(tB,tC,'split',['23582'],'перешли другу'),
(tC,tD,'full',['11816','44504'],('MAN CAVE FORGE','ФЛОРИДА',None)),
(tD,tE,'split',['4567'],'мечта всех мужчин'),
(tE,tF,'img','aerial.png',('КОМЬЮНИТИ','ИЗ ОБЫЧНЫХ ГАРАЖЕЙ')),
(tF,tG,'img','cave.png',('MAN CAVE','МУЖСКАЯ БЕРЛОГА')),
(tG,tH,'split',['23501','4295','8711','43599'],'спортзал · приставка · бар'),
(tH,tI,'split',['43599'],'любое хобби помещается'),
(tI,tJ,'split',['31974','2049','4567'],'машины · мотоциклы · лодка'),
(tJ,tK,'split',['778','44858'],'своя мастерская'),
(tK,tL,'transform','41389',None),
(tL,tM,'full',['15919'],('СРАБОТАЕТ','В СНГ',None)),
(tM,tN,'split',['16125'],'забирай идею'),
(tN,tO,'cta','4805',None),(tO,T+1,'end','4132',None)]
json.dump(SEG,open(D+'seg.json','w'),ensure_ascii=False,indent=0)
I0=int(os.environ.get('I0','0')); I1=int(os.environ.get('I1',str(10**9)))
head=None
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
def clip(seg,lt,w,h,vf=GRADE):
    global cur,curkey
    ids=seg[3] if isinstance(seg[3],list) else [seg[3]]; k=int(lt//SUBCUT)%len(ids) if len(ids)>1 else 0
    key=(seg[0],k,w,h,vf)
    if curkey!=key:
        if cur is not None:
            try: cur.p.kill(); cur.p.wait()
            except Exception: pass
        cur=reader(HOME+f'/stock/c{ids[k]}.mp4',w,h,(lt%SUBCUT) if len(ids)>1 else lt,vf); curkey=key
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
def door(d,x0,y0,x1,y1,col):
    d.rounded_rectangle((x0,y0,x1,y1),14,fill=col)
    for k in range(1,6): yy=y0+(y1-y0)*k/6; d.line([(x0+12,yy),(x1-12,yy)],fill=(30,32,40),width=5)
def transform(top,lt):
    d=ImageDraw.Draw(top,'RGBA'); ctext(d,80,'ПЕРЕИЗОБРЕЛИ ГАРАЖ',fitf(OSW,'ПЕРЕИЗОБРЕЛИ ГАРАЖ',900,100),WH)
    k=spring(lt/0.5)
    if k>0:
        s=0.8+0.2*min(1.05,k); cx,cy=270,520; bw,bh=190*s,230*s
        d.rounded_rectangle((cx-bw,cy-bh,cx+bw,cy+bh),30,fill=(22,24,31,235),outline=(120,124,140),width=3)
        door(d,cx-bw*0.6,cy-bh*0.62,cx+bw*0.6,cy+bh*0.25,(120,124,140)); ctext(d,cy+bh*0.42,'ГАРАЖ',fitf(OSW,'ГАРАЖ',bw*1.6,int(64*s)),WH,cx)
    arrow(d,480,520,600,520,ease((lt-0.5)/0.4))
    k2=spring((lt-0.8)/0.5)
    if k2>0:
        s=0.8+0.2*min(1.05,k2); cx,cy=810,520; bw,bh=200*s,240*s
        glowbox(top,(cx-bw,cy-bh,cx+bw,cy+bh)); d=ImageDraw.Draw(top,'RGBA')
        d.rounded_rectangle((cx-bw,cy-bh,cx+bw,cy+bh),30,fill=(22,24,31,235),outline=OR,width=4)
        door(d,cx-bw*0.6,cy-bh*0.62,cx+bw*0.6,cy+bh*0.25,OR); ctext(d,cy+bh*0.42,'MAN CAVE',fitf(OSW,'MAN CAVE',bw*1.7,int(64*s)),WH,cx)
    if lt>1.6:
        b=spring((lt-1.6)/0.5); plate(top,W/2,800+int(30*(1-min(1,b))),'ВСЁ РЕШАЕТ УПАКОВКА',MS(46),OR,WH,rot=-2)
def segat(t):
    sg=[s for s in SEG if s[0]<=t<s[1]] or [SEG[-1]]; return sg[0]
cuts=[]; pops=[]; prev=None; prevsub=None
for i in range(N):
    t=i/FPS; seg=segat(t); lt=t-seg[0]; mode=seg[2]
    sub=(seg[0],int(lt//SUBCUT)) if isinstance(seg[3],list) and len(seg[3])>1 else seg[0]
    if sub!=prevsub: cuts.append(round(t,2)); prevsub=sub
    if seg is not prev:
        if mode in('transform','img'): pops.append(round(t+0.05,2))
        prev=seg
json.dump({'cuts':cuts,'pops':pops,'T':T},open(D+'events.json','w'))
I1=min(I1,N); head=reader(D+'head.mp4',W,H,I0/FPS,HEAD_GRADE)
proc=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','veryfast','-crf','20','-pix_fmt','yuv420p',D+f'part{I0}.mp4'],stdin=subprocess.PIPE)
for i in range(I0,I1):
    t=i/FPS; hf=head(); seg=segat(t); lt=t-seg[0]; mode=seg[2]
    if mode in('full','cta','img'):
        if mode=='img': img=zoomcrop(loadimg(seg[3]),1.0+0.12*ease(lt/(seg[1]-seg[0])))
        else: img=zoomcrop(Image.fromarray(clip(seg,lt,W,H)),1.0+0.06*(1-ease((lt%SUBCUT)/0.35))+0.02*(lt%SUBCUT))
        img=Image.fromarray((np.array(img.convert('RGB')).astype(np.float32)*(0.62 if mode=='full' else 0.55 if mode=='cta' else 0.85)).astype(np.uint8)); d=ImageDraw.Draw(img)
        if mode=='full':
            l1,l2,pl=seg[4]; k=spring(lt/0.5) if seg[0]>0 or lt<0.1 else spring(t/0.5)
            if seg[0]==hb[1]: k=1
            s=min(1,0.6+0.4*k); ctext(d,600,l1,fitf(OSW,l1,980,int(150*s)),WH); ctext(d,770,l2,fitf(OSW,l2,1000,int(220*s)),OR)
            if pl: k2=spring(lt/0.5); plate(img,W/2,1060-int(30*(1-min(1,k2))),pl,MS(70),OR,WH,rot=-2)
        elif mode=='img':
            l1,l2=seg[4]; k=spring(lt/0.5); plate(img,W/2,300-int(40*(1-min(1,k))),l1,OSW(110),OR,WH,rot=-2,pad=(36,4))
            if lt>0.5: plate(img,W/2,470,l2,MS(54),DK,WH,pad=(28,12),outline=OR)
        else:
            k=spring(lt/0.5); ctext(d,500,'ПИШИ В КОММЕНТАРИЯХ',fitf(OSW,'ПИШИ В КОММЕНТАРИЯХ',980,int(120*min(1,0.6+0.4*k))),WH)
            if lt>0.3: k2=spring((lt-0.3)/0.5); plate(img,W/2,690+int(30*(1-min(1,k2))),'ИДЕЯ',OSW(220),OR,WH,rot=-3,pad=(60,0))
            if lt>0.9: plate(img,W/2,1060,'КАК УПАКОВАТЬ В КАЗАХСТАНЕ — В ДИРЕКТ',fitf(MS,'КАК УПАКОВАТЬ В КАЗАХСТАНЕ — В ДИРЕКТ',900,44),DK,WH,pad=(28,12),outline=OR)
    else:
        if mode in('split','end'):
            ll=lt%SUBCUT if isinstance(seg[3],list) else lt
            top=zoomcrop(Image.fromarray(clip(seg,lt,W,960)),1.0+0.05*(1-ease(ll/0.35))+0.015*ll)
        else:
            top=Image.fromarray(clip(seg,lt,W,960,GRADE+',boxblur=18:2,eq=brightness=-0.22'))
            {'transform':transform}[mode](top,lt)
        top=top.convert('RGB')
        if mode=='end':
            top=Image.fromarray((np.array(top).astype(np.float32)*0.6).astype(np.uint8)); dd=ImageDraw.Draw(top)
            k=spring(lt/0.5); ctext(dd,300,'У МЕНЯ ПРО БИЗНЕС',OSW(int(110*min(1,0.6+0.4*k))),WH)
            if lt>0.3: plate(top,W/2,470,'ПОДПИШИСЬ',OSW(120),OR,WH,rot=-2,pad=(40,6))
        if False:
            dd=ImageDraw.Draw(top); k=spring(lt/0.5); ctext(dd,180,'?',OSW(int(420*min(1.05,0.5+0.5*k))),OR)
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
        ft=MS(52,900); y=1690 if mode not in('full','img') else 1500; parts=[(w.upper(),OR if j==act else WH) for j,w in enumerate(words)]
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
