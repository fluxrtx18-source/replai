import os
HERE = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(HERE, 'draw.py')).read().split('# A:')[0])  # background and colours only; no fonts
from PIL import Image, ImageDraw
import numpy as np
def bez(p0,p1,p2,p3,n=300):
    t=np.linspace(0,1,n)[:,None]; p=[np.array(q,float) for q in (p0,p1,p2,p3)]
    return [tuple(x) for x in ((1-t)**3*p[0]+3*(1-t)**2*t*p[1]+3*(1-t)*t**2*p[2]+t**3*p[3])]
def path(start,*curves):
    pts=[start]
    for c in curves:
        pts+=bez(pts[-1],*c)
    return pts
T,B=949,2738
# stem + serifs (one outline); concave brackets as cubics
sx0,sx1=1520,1770
stem=[(1296,T),(1770,T),(1770,B-62)]
stem+=bez((1770,B-62),(1790,B-30),(1900,B-10),(1980,B-4))[1:]   # bracketed right baseline serif (tip thin)
stem+=[(1980,B),(1296,B),(1296,B-5)]
stem+=bez((1296,B-5),(1420,B-14),(1500,B-30),(1520,B-95))[1:]    # left baseline serif bracket
stem+=[(1520,T+150)]
stem+=bez((1520,T+150),(1500,T+60),(1420,T+30),(1296,T+14))[1:]  # left top serif bracket
# bowl ring
outer=path((1700,T),((2300,T),(2640,1110),(2640,1420)),((2640,1730),(2330,1905),(1900,1905)))
outer+=[(1700,1905)]
inner=path((1770,1050),((2120,1050),(2370,1190),(2370,1390)),((2370,1620),(2170,1790),(1770,1790)))
# leg
leg=[(2000,1790),(2380,1700),(2380,1800)]
leg+=bez((2380,1800),(2470,2030),(2640,2400),(2725,2640))[1:]
leg+=bez((2725,2640),(2740,2690),(2775,2722),(2815,B))[1:]
leg+=[(2320,B)]
leg+=bez((2320,B),(2390,B-10),(2430,B-35),(2445,B-90))[1:]
leg+=[(2038,1850)]
m=Image.new('L',(S,S),0); d=ImageDraw.Draw(m)
for poly in (stem,outer,leg): d.polygon(poly,fill=255)
d.polygon(inner,fill=0)
im=base()
im.paste(Image.new('RGB',(S,S),CREAM),(0,0),m)
ImageDraw.Draw(im).rectangle([1434,2983,2662,3127],fill=COPPER)
im=im.convert('RGB').resize((1024,1024),Image.LANCZOS)
im.save('R.png'); im.resize((120,120),Image.LANCZOS).save('R-120.png'); im.resize((60,60),Image.LANCZOS).save('R-60.png')
