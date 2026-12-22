# сайт onswer.ai -> верхняя половина кадра (1080x960)
from PIL import Image,ImageDraw,ImageFilter
s=Image.open('onswer.png').convert('RGB'); W,H=1080,960
bg=s.crop((130,80,150,700)).resize((W,H),Image.BICUBIC)
c=s.crop((210,130,1360,690)); c=c.resize((W,int(c.height*W/c.width)),Image.LANCZOS)
m=Image.new('L',c.size,0); ImageDraw.Draw(m).rectangle((24,30,c.width-24,c.height-30),fill=255); m=m.filter(ImageFilter.GaussianBlur(14))
bg.paste(c,(0,110),m); bg.save('onswer_top.png')
