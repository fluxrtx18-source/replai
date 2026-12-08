import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
S=4096; OUT=1024
BG=(0x1B,0x19,0x17); RAISED=(0x29,0x25,0x22); COPPER=(0xD2,0x9A,0x77); TEXT2=(0xBE,0xB2,0xA7); CREAM=(0xF3,0xED,0xE6)
def base():
    im=Image.new('RGB',(S,S),BG)
    # soft warm glow, top-left
    g=Image.new('L',(S,S),0); d=ImageDraw.Draw(g)
    d.ellipse((-S*0.2,-S*0.25,S*0.95,S*0.9),fill=255)
    g=g.filter(ImageFilter.GaussianBlur(S*0.18))
    im.paste(Image.new('RGB',(S,S),RAISED),(0,0),g.point(lambda v:int(v*0.9)))
    return im
def heart(cx,cy,r,n=720):
    pts=[]
    for i in range(n):
        t=2*math.pi*i/n
        x=16*math.sin(t)**3; y=13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t)
        pts.append((cx+x*r/17, cy-y*r/17-r*0.1))
    return pts
def bubble(d,box,fill,tail='left'):
    x0,y0,x1,y1=box; w=x1-x0; h=y1-y0
    d.rounded_rectangle(box,radius=int(min(w,h)*0.46),fill=fill)
    if tail=='left':
        d.polygon([(x0+w*0.16,y1-h*0.22),(x0+w*0.06,y1+h*0.20),(x0+w*0.42,y1-h*0.06)],fill=fill)
    else:
        d.polygon([(x1-w*0.16,y1-h*0.22),(x1-w*0.06,y1+h*0.20),(x1-w*0.42,y1-h*0.06)],fill=fill)
def save(im,name):
    im.resize((OUT,OUT),Image.LANCZOS).save(name+'.png')

# A: copper bubble, heart cut out
im=base(); d=ImageDraw.Draw(im)
bubble(d,(S*0.17,S*0.22,S*0.83,S*0.72),COPPER)
d.polygon(heart(S*0.5,S*0.485,S*0.17),fill=BG)
save(im,'A-bubble-heart')

# B: serif R with copper rule
im=base(); d=ImageDraw.Draw(im)
f=ImageFont.truetype('/System/Library/Fonts/NewYork.ttf',int(S*0.62))
try:
    f.set_variation_by_axes([600,  int(S*0.62) if False else 36])
except Exception as e:
    try: f.set_variation_by_name('Semibold')
    except Exception as e2: print('font var',e,e2)
bb=d.textbbox((0,0),'R',font=f)
tw=bb[2]-bb[0]; th=bb[3]-bb[1]
x=(S-tw)/2-bb[0]; y=(S-th)/2-bb[1]-S*0.05
d.text((x,y),'R',font=f,fill=CREAM)
rw=S*0.30; d.rectangle(((S-rw)/2,y+bb[3]+S*0.06,(S+rw)/2,y+bb[3]+S*0.06+S*0.035),fill=COPPER)
save(im,'B-serif-R')

# C: two bubbles, conversation + copper reply with heart
im=base(); d=ImageDraw.Draw(im)
bubble(d,(S*0.13,S*0.17,S*0.66,S*0.52),TEXT2,'left')
# outline-ish: punch inner to make it a ring
d.rounded_rectangle((S*0.13+S*0.035,S*0.17+S*0.035,S*0.66-S*0.035,S*0.52-S*0.035),radius=int(S*0.35*0.46-S*0.035),fill=BG)
bubble(d,(S*0.34,S*0.42,S*0.87,S*0.80),COPPER,'right')
d.polygon(heart(S*0.605,S*0.62,S*0.105),fill=BG)
save(im,'C-two-bubbles')

# contact sheet incl. small sizes
names=['A-bubble-heart','B-serif-R','C-two-bubbles']
sheet=Image.new('RGB',(3*560+40,760),(40,38,36)); sd=ImageDraw.Draw(sheet)
lab=ImageFont.truetype('/System/Library/Fonts/SFNS.ttf',34)
for i,n in enumerate(names):
    ic=Image.open(n+'.png')
    m=Image.new('L',(512,512),0); ImageDraw.Draw(m).rounded_rectangle((0,0,511,511),radius=115,fill=255)
    sheet.paste(ic.resize((512,512),Image.LANCZOS),(40+i*560,40),m)
    for j,sz in enumerate([120,60]):
        mm=Image.new('L',(sz,sz),0); ImageDraw.Draw(mm).rounded_rectangle((0,0,sz-1,sz-1),radius=int(sz*0.225),fill=255)
        sheet.paste(ic.resize((sz,sz),Image.LANCZOS),(40+i*560+j*150,580),mm)
    sd.text((40+i*560+300,610),n[0],font=lab,fill=(243,237,230))
sheet.save('options.png'); print('ok')
