from look import *
from PIL import ImageOps
from pathlib import Path
W,H=864,486
gy=370
def sky(z,dx=0,full=False):
    out=Image.new('RGBA',(W,H),'#222133')
    def slot(name,idx,xx,py):out.alpha_composite(frame(name,idx),(xx,py))
    def tile(name,idx,offset,y):
        a=frame(name,idx)
        for x in range(-int(offset)%a.width-a.width,W,a.width):out.alpha_composite(a,(x,y))
    slot('Firmament',z,0,0)
    slot('Celestial',z,440-120,[104,192,103,181][z]-120)
    tile('Cloudbank',z,dx*.04+65,0)
    tile('Pinnacles',z,dx*.12+180,90)
    if full:
        tile('Firwood',z,dx*.23+100,152)
        tile('Orchard',z,dx*.39+406,210)
    for i in range(8):
        slot('Causeway',[0,3,4,2,1,5,0,4][i],i*128,gy-13)
    return out
if __name__=='__main__':
    layers=len(sys.argv)>1
    out=Image.new('RGB',(W*2,390*2))
    for i in range(4):
        img=sky(i,0,layers)
        out.paste(img.crop((0,0,864,390)),(i%2*W,i//2*390))
    out.save(T/'sky.png')
