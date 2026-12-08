import json
from PIL import Image, ImageDraw, ImageFont, ImageFilter
W,H=1320,2868; BG=(0x1B,0x19,0x17); RAISED=(0x29,0x25,0x22); COPPER=(0xD2,0x9A,0x77); CREAM=(0xF3,0xED,0xE6); BORDER=(0x74,0x66,0x5B)
T={t['lang']:t['final'] for t in json.load(open('../l10n4c/translations.json'))}
CAP={'en':["Always know what to say next.","Calm, heartfelt or playful. You choose the tone.","Private by design. Everything stays on your device."]}
for l in ['de','es','fr','it','pt']: CAP[l]=list(T[l]['captions'])
CAP['es'][1]='Tranquilo, sincero o juguetón. Tú eliges.'
CAP['it'][1]='Calmo, sincero o giocoso. Scegli tu.'
CAP['fr'][1]='Calme, sincère ou enjoué. À vous de choisir.'
json.dump(CAP,open('captions.json','w'),ensure_ascii=False,indent=1)
def font(sz):
    f=ImageFont.truetype('/System/Library/Fonts/NewYork.ttf',sz)
    try:
        axes=f.get_variation_axes(); vals=[]
        for a in axes:
            n=a.get('name',b'').decode() if isinstance(a.get('name'),bytes) else str(a.get('name'))
            vals.append(600 if 'eight' in n else (min(max(sz/4, a['minimum']), a['maximum']) if 'ptical' in n else a['default']))
        f.set_variation_by_axes(vals)
    except Exception as e: print('axes',e)
    return f
def wrap(d,text,f,maxw):
    words=text.split(); lines=[]; cur=''
    for w in words:
        t=(cur+' '+w).strip()
        if d.textlength(t,font=f)<=maxw: cur=t
        else: lines.append(cur); cur=w
    lines.append(cur); return lines
def bg():
    im=Image.new('RGB',(W,H),BG)
    g=Image.new('L',(W,H),0); ImageDraw.Draw(g).ellipse((-W*0.3,-H*0.2,W*1.1,H*0.45),fill=255)
    g=g.filter(ImageFilter.GaussianBlur(260))
    im.paste(Image.new('RGB',(W,H),RAISED),(0,0),g); return im
X=96; MAXW=W-2*X
for l,caps in CAP.items():
    for i,c in enumerate(caps,1):
        im=bg(); d=ImageDraw.Draw(im)
        sz=112
        while True:
            f=font(sz); lines=wrap(d,c,f,MAXW)
            if len(lines)<=3 or sz<=80: break
            sz-=4
        lh=int(sz*1.16); y=190
        for ln in lines: d.text((X,y),ln,font=f,fill=CREAM); y+=lh
        y+=int(sz*0.30); d.rectangle((X,y,X+120,y+8),fill=COPPER)
        top=730  # same for every shot so a set lines up
        shot=Image.open(f'raw/{l}-{i}.png').convert('RGB'); sw=1080; sh=round(shot.height*sw/shot.width)
        shot=shot.resize((sw,sh),Image.LANCZOS); sx=(W-sw)//2
        # shadow
        sh_m=Image.new('L',(W,H),0); ImageDraw.Draw(sh_m).rounded_rectangle((sx,top+24,sx+sw,top+sh+24),radius=72,fill=170)
        im.paste(Image.new('RGB',(W,H),(8,7,6)),(0,0),sh_m.filter(ImageFilter.GaussianBlur(40)))
        m=Image.new('L',(sw,sh),0); ImageDraw.Draw(m).rounded_rectangle((0,0,sw-1,sh-1),radius=72,fill=255)
        im.paste(shot,(sx,top),m)
        ImageDraw.Draw(im).rounded_rectangle((sx-2,top-2,sx+sw+1,top+sh+1),radius=74,outline=BORDER,width=3)
        im.save(f'final/{l}-{i}.png'); print(l,i,sz,len(lines))
