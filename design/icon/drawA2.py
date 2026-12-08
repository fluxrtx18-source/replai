import math
from PIL import Image, ImageDraw, ImageFilter
exec(open('draw.py').read().split('# A:')[0])  # reuse base(), heart(), constants
def smooth(mask,r):  # rounds sharp joins: blur then threshold
    return mask.filter(ImageFilter.GaussianBlur(r)).point(lambda v:255 if v>=128 else 0)
im=base()
m=Image.new('L',(S,S),0); d=ImageDraw.Draw(m)
x0,y0,x1,y1=S*0.17,S*0.22,S*0.83,S*0.71; w=x1-x0; h=y1-y0
d.rounded_rectangle((x0,y0,x1,y1),radius=int(h*0.46),fill=255)
d.polygon([(x1-w*0.44,y1-h*0.04),(x1-w*0.05,y1+h*0.23),(x1-w*0.20,y1-h*0.30)],fill=255)
m=smooth(m,22)
hm=Image.new('L',(S,S),0); ImageDraw.Draw(hm).polygon(heart(S*0.5,S*0.478,S*0.165),fill=255)
m=Image.composite(Image.new('L',(S,S),0),m,hm)
im.paste(Image.new('RGB',(S,S),COPPER),(0,0),m)
im.resize((OUT,OUT),Image.LANCZOS).save('A2-reply-heart.png')
sheet=Image.new('RGB',(2*560+40,760),(40,38,36))
for i,n in enumerate(['A-bubble-heart','A2-reply-heart']):
    ic=Image.open(n+'.png')
    for j,(sz,y,x) in enumerate([(512,40,40),(120,580,40),(60,580,190)]):
        mm=Image.new('L',(sz,sz),0); ImageDraw.Draw(mm).rounded_rectangle((0,0,sz-1,sz-1),radius=int(sz*0.225),fill=255)
        sheet.paste(ic.resize((sz,sz),Image.LANCZOS),(x+i*560,y),mm)
sheet.save('A-vs-A2.png'); print('ok')
