from PIL import Image,ImageFilter
s=Image.open('onswer.png').convert('RGB'); W,H=1080,960
bg=s.resize((W,int(s.height*W/s.width))).resize((W,H)).filter(ImageFilter.GaussianBlur(30))
c=s.resize((1040,int(s.height*1040/s.width)),Image.LANCZOS); bg.paste(c,(20,(H-c.height)//2-60)); bg.save('onswer_top.png')
