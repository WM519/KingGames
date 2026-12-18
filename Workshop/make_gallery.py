from catalog import *
import base64,io
def data(im):
    if isinstance(im,Image.Image):
        buf=io.BytesIO()
        im.save(buf,format='PNG',optimize=True)
        b=buf.getvalue()
    else:b=im.read_bytes()
    return 'data:image/png;base64,'+base64.b64encode(b).decode()
meta=records()
for item in meta:
    im=spr(item)
    item['thumb']=data(im.crop(im.getbbox()))
    item['data']=data(root/item['sheet'])
# Pack the scene in four rows for browsers with a 4096 texture limit.
src=Image.open(test/'Twilight_sheet.png').convert('RGB')
packed=Image.new('RGB',(4096,2048))
for i in range(16):
    cell=src.crop((i*1024,0,(i+1)*1024,512))
    packed.paste(cell,((i%4)*1024,(i//4)*512))
meta.append(dict(id='Twilight',code='Dusk',group='Scene',title='暮潮河岸',about='16 帧循环。双塔王城、风车与八位人物分别成层。水面倒影单独绘在第 28 层，移动物件时可一起调整。',w=1024,h=512,n=16,cols=4,layers=29,pivot=dict(x=512,y=380),ms=[150]*16,tags=[dict(key='Dusk',title='黄昏',a=0,b=15)],ase='Aseprite/Twilight.aseprite',data=data(packed)))
html=Path('Workshop/gallery.html').read_text(encoding='utf-8')
html=html.replace('@@DATA@@',json.dumps(meta,ensure_ascii=False,separators=(',',':'))).replace('@@BACK@@',data(test/'backdrop.png')).replace('@@CREST@@',data(medallion()))
(root/'index.html').write_text(html,encoding='utf-8')
print('Viewer bytes', (root/'index.html').stat().st_size)
