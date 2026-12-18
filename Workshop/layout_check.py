"""Serve an in-memory development fixture on loopback only. No filesystem routes."""
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit
from functools import lru_cache
from catalog import *
import signal
from threading import Thread,Timer
import base64
from io import BytesIO

def picture(im):
    b=BytesIO()
    im.save(b,format='PNG')
    return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode('ascii')

def fixture():
    data=records()
    for r in data:
        art=spr(r)
        r['thumb']=picture(art.crop(art.getbbox()))
        r['data']=picture(Image.open(root/r['sheet']))
        for key in ('ase','json','sheet','png'):
            r[key]='#preview'
    src=Image.open(test/'Twilight_sheet.png').convert('RGB')
    sheet=Image.new('RGB',(4096,2048))
    for k in range(16):sheet.paste(src.crop((k*1024,0,k*1024+1024,512)),(k%4*1024,k//4*512))
    data.append(dict(id='Dusk',code='Dusk',group='Scene',title='暮潮河岸',about='16 帧循环。双塔王城、风车与八位人物分别成层。水面倒影单独绘在第 28 层，移动物件时可一起调整。',w=1024,h=512,n=16,cols=4,layers=29,pivot={'x':512,'y':380},ms=[150]*16,tags=[{'key':'Dusk','title':'黄昏','a':0,'b':15}],ase='#preview',data=picture(sheet)))
    doc=Path('Workshop/gallery.html').read_text(encoding='utf-8')
    testscript=Path('Workshop/check_layout.js').read_text(encoding='utf-8')
    doc=doc.replace('@@DATA@@',json.dumps(data,ensure_ascii=False,separators=(',',':'))).replace('@@CREST@@',picture(medallion())).replace('@@BACK@@',picture(Image.open(test/'backdrop.png')))
    doc=doc.replace('</body>','<output id="report" role="status" style="max-width:96vw;display:block;margin:10px auto 20px;color:#95d3ba"></output><script>'+testscript+'</script></body>')
    return doc.encode('utf-8')
def wrap(w,h,scale):
    return f'<!doctype html><html lang="zh"><meta charset="utf-8"><title>暮潮王国 · {w} × {h}</title><body style="margin:0;background:#131326"><iframe title="布局测试" src="/preview" width="{w}" height="{h}" style="display:block;border:none;transform-origin:top left;transform:scale({scale})"></iframe></body></html>'.encode('utf-8')
class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        p=urlsplit(self.path).path
        if p not in pages:
            self.send_response(404)
            self.end_headers()
            return
        page=pages[p]
        self.send_response(200)
        self.send_header('Content-Type','text/html; charset=UTF-8')
        self.send_header('Content-Security-Policy',"default-src 'none'; img-src data: blob:; style-src 'unsafe-inline'; script-src 'unsafe-inline'; frame-src 'self'; base-uri 'none'; form-action 'none'")
        self.send_header('Cache-Control','no-store')
        self.send_header('Content-Length',str(len(page)))
        self.end_headers()
        self.wfile.write(page)
if __name__=='__main__':
    body=fixture()
    pages={'/preview':body,'/test':body,'/wide':wrap(1440,960,.78),'/compact':wrap(1040,760,1),'/phone':wrap(390,844,1)}
    server=ThreadingHTTPServer(('127.0.0.1',0),Handler)
    print('Preview fixture: http://127.0.0.1:'+str(server.server_port)+'/preview',flush=True)
    Timer(1200,server.shutdown).start()
    try:server.serve_forever()
    except KeyboardInterrupt:pass
    server.server_close()

