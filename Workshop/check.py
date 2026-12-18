from PIL import Image,ImageDraw, ImageOps
from pathlib import Path
import sys
root=Path('Tidewatch')
def view(pat,scale,n=2,rows='0',sheet='Sheets',bg=0):
    imgs=[]
    for p in pat.split(','):
        for fn in sorted((root/sheet).rglob(p+'*.png')):
            sheetimg=Image.open(fn).convert('RGBA')
            w,h=Image.open(root/'PNG'/fn.parent.name/fn.name).size
            cols=sheetimg.width//w
            idx=range(cols*(sheetimg.height//h)) if rows=='all' else [int(i) for i in rows.split(',')]
            for i in idx:
                u,v=i%cols*w,i//cols*h
                imgs.append(sheetimg.crop((u,v,u+w,v+h)))
    if not imgs:raise SystemExit('Nothing found')
    W,H=max(i.width for i in imgs),max(i.height for i in imgs)
    cw,ch=W+4,H+4
    out=Image.new('RGBA',(cw*n,ch*((len(imgs)+n-1)//n)),'#24213d')
    def paint(i,im):
        x,y=i%n*cw,i//n*ch
        card=Image.new('RGBA',(cw-1,ch-1))
        d=ImageDraw.Draw(card)
        for j in range(ch-1):
            if bg==0:
                a,b=(102,119,162),(255,198,147)
                t=(j/ch)**1.7
                c=tuple(round(x*(1-t)+y*t) for x,y in zip(a,b)) if j<ch-6 else (66,71,76) if j==ch-6 else (39,41,56)
            else: c=['#fff','#737f94','#eee2c4','#2b2942'][bg%4]
            d.line((0,j,cw,j),fill=c)
        card.alpha_composite(im,((cw-im.width)//2,ch-2-im.height))
        out.alpha_composite(card,(x,y))
    for k,im in enumerate(imgs):paint(k,im)
    out.convert('RGB').resize((out.width*scale,out.height*scale),Image.Resampling.NEAREST).save('Workshop/test/inspect.png')
view(sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4],bg=int(sys.argv[5]) if len(sys.argv)>5 else 0)
