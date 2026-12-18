from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import sys
T=Path('Workshop/dawn/tmp')
def frame(name,i=0):
    p=T/(name+'.png')
    w,h,c,n,*_=map(int,(T/(name+'.csv')).read_text().splitlines()[0].split())
    assert i<n
    x,y=i%c*w,i//c*h
    with Image.open(p) as f:return f.crop((x,y,x+w,y+h)).convert('RGBA')
def table(args,scale=4,ncol=4,bg='dusk'):
    pics=[]
    for spec in args.split(','):
        name,_,idx=spec.partition(':')
        n=int((T/(name+'.csv')).read_text().splitlines()[0].split()[3])
        for i in (range(n) if not idx else [int(s)for s in idx.split('.')]):pics.append(frame(name,i))
    w,h=max(a.width for a in pics)+4,max(a.height for a in pics)+4
    out=Image.new('RGBA',(w*ncol,h*((len(pics)+ncol-1)//ncol)),'#171a2e')
    d=ImageDraw.Draw(out)
    a,b=({'dusk':((78,66,106),(227,167,127)),'night':((25,29,55),(54,67,93)),'light':((239,237,212),(238,225,173)),'grey':((105,112,139),(107,112,139))})[bg]
    for i,p in enumerate(pics):
        x,y=i%ncol*w,i//ncol*h
        for v in range(h-1):
            q=(v/h)**1.5
            d.line((x,y+v,x+w-2,y+v),fill=tuple(round(c+(r-c)*q)for c,r in zip(a,b)))
        out.alpha_composite(p,(x+(w-p.width)//2,y+h-p.height-2))
    out.resize((out.width*scale,out.height*scale),Image.Resampling.NEAREST).convert('RGB').save(T/'look.png')
if __name__=='__main__':table(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4])
