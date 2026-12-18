from PIL import Image, ImageDraw, ImageOps
from pathlib import Path
P=Path('Tidewatch/PNG/Characters')
files=sorted(P.glob('*.png'))
sprites=[Image.open(fn).convert('RGBA') for fn in files]
def lineup(vis,name,scale=3):
    data=[a.crop((a.getbbox()[0],0,a.getbbox()[2],a.height)) for a in vis]
    w=sum(a.width for a in data)+10*len(data)+14
    h=max(a.height for a in data)+14
    out=Image.new('RGBA',(w,h))
    dr=ImageDraw.Draw(out)
    for y in range(h):
        a,b=(68,73,115),(255,206,151)
        q=round((y/h)**1.5*28)/28
        dr.line((0,y,w,y),fill=tuple(round(c*(1-q)+d*q) for c,d in zip(a,b)))
    dr.rectangle((0,h-11,w,h),fill='#29273e')
    dr.line((0,h-11,w,h-11),fill='#815666')
    dr.line((0,h-10,w,h-10),fill='#523d54')
    x=12
    for a in data:
        out.alpha_composite(a,(x,h-a.height-7))
        x+=a.width+10
    out.resize((w*scale,h*scale),Image.Resampling.NEAREST).save('Workshop/test/'+name+'.png')
lineup(sprites[:6],'First_Company')
