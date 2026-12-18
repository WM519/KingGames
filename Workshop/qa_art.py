from catalog import *
from itertools import groupby
import subprocess,sys,os,concurrent.futures
from collections import defaultdict
from hashlib import sha256
import numpy as np
sdir=Path(os.getenv('USERPROFILE','.'))/'.codex/skills/create-game-assets/scripts'
all_items=records()
checks=defaultdict(list)
for rec in all_items:
    for key in ('png','sheet'):
        w,h=rec['w'],rec['h']
        if key=='sheet':
            w*=rec['cols']
            h*=rec['n']//rec['cols']
        limit=64 if rec['group']=='Characters' else 96
        checks[(w,h,limit,True)].append(root/rec[key])
for name,size,ext,limit in [('Characters',(1856,1208),'png',12000),('Buildings',(2240,2370),'png',12000),('Twilight',(2048,1024),'png',65536),('Twilight_native',(1024,512),'png',65536),('Twilight',(1024,512),'gif',256)]:
    checks[(*size,limit,False)].append(root/'Preview'/f'{name}.{ext}')
def check(args):
    dims,paths=args
    w,h,limit,alpha=dims
    cmd=[sys.executable,str(sdir/'asset_report.py')]+list(map(str,paths))+['--expect-size',f'{w}x{h}','--max-colors',str(limit),'--json']+(['--require-alpha'] if alpha else [])
    run=subprocess.run(cmd,capture_output=True,text=True)
    j=json.loads(run.stdout)
    if not j['ok']:print('FAIL',j)
    return j
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as e:
    result=list(e.map(check,checks.items()))
qa={'ok':all(q['ok'] for q in result),'assets':[a for x in result for a in x['assets']]}
(root/'Info'/'raster-report.json').write_text(json.dumps(qa,indent=2).replace('Tidewatch/',''),encoding='utf8')
print('Raster checks',len(qa['assets']),qa['ok'])
assert qa['ok']
pics=sorted((root/'PNG').glob('*/*.png'))
cmd=[sys.executable,str(sdir/'build_preview_sheet.py')]+list(map(str,pics))+['--columns','4','--cell-size','208','--out',str(test/'checker_preview.png')]
subprocess.run(cmd,check=True)
# Native scale, with no resampling
for group,start,count,w,h in [('Cast',0,12,170,95),('Town',12,12,400,330)]:
    cols=4 if start==0 else 3
    cc=Image.new('RGBA',(cols*w,count//cols*h))
    draw=ImageDraw.Draw(cc)
    for i,rec in enumerate(all_items[start:start+count]):
        x=i%cols*w
        y=i//cols*h
        draw.rectangle((x,y,x+w-1,y+h-1),fill=('#9b8693' if i%2==1 else '#746f88'))
        draw.line((x,y+h-6,x+w,y+h-6),fill='#383249')
        cc.alpha_composite(spr(rec),(x+(w-rec['w'])//2,y+h-rec['h']-2))
    cc.save(test/(group+'_native.png'))
print('Palette coverage')
pal={(0,0,0,0)}
for l in (root/'Info/Tidewatch.gpl').read_text(encoding='utf-8').splitlines()[3:]:
    pal.add(tuple(int(v) for v in l.split()[:4]))
use=set()
for rec in all_items:
    m=Image.open(root/rec['sheet']).convert('RGBA')
    use.update(c for n,c in m.getcolors(500))
assert not use-pal, use-pal
print('Shared swatches',len(pal)-1,'used',len(use)-1)

