"""Open each finished .aseprite in Aseprite, export untrimmed data, verify decoded pixels."""
import json,sys,os,subprocess,concurrent.futures
from pathlib import Path
from PIL import Image
from collections import Counter
import numpy as np
root=Path('Tidewatch')
engine=Path(os.getenv('ASEPRITE','D:/aseprite/Aseprite.v1.3.rc4/aseprite.exe'))
def cli(fn):
    kind=fn.parent.name
    stem=fn.stem
    p=root/'Sheets'/kind
    final=p/(stem+'.png')
    jsonpath=p/(stem+'.json')
    tmp=Path('Workshop/test')/(stem+'_reload.png')
    cols=12 if stem.startswith(('01_', '02_')) else 8
    args=['-b','--list-layers','--list-tags','--list-slices',str(fn),'--sheet',str(final),'--sheet-type','rows','--sheet-columns',str(cols),'--format','json-array','--data',str(jsonpath)]
    run=subprocess.run([engine]+args,check=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    if run.stdout: print(run.stdout.decode(errors='replace')[:300])
    meta=json.loads(jsonpath.read_text(encoding='utf-8'))
    meta['meta']['image']=final.name
    jsonpath.write_text(json.dumps(meta,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    with Image.open(Path('Workshop/test')/(stem+'_sheet.png')) as im:
        ref=np.asarray(im.convert('RGBA'))
    with Image.open(final) as im:
        packed=np.asarray(im.convert('RGBA'))
    with Image.open(root/'PNG'/kind/final.name) as im:
        still=np.asarray(im.convert('RGBA'))
    h,w=still.shape[:2]
    assert packed.shape[:2]==(h*len(meta['frames'])//cols,w*cols)
    assert max(packed.shape)<=4096
    scan=[]
    for idx,desc in enumerate(meta['frames']):
        x,y=idx%cols*w,idx//cols*h
        assert desc['frame']==dict(x=x,y=y,w=w,h=h) and desc['duration']>0
        scan.append(packed[y:y+h,x:x+w])
    sheet=np.hstack(scan)
    diff=np.sum(sheet!=ref)
    assert not diff,(fn,'pixel mismatch',diff)
    assert not np.any(still!=sheet[:,:w]),(fn,'frame zero differs')
    assert (len(meta['frames'])*w,h)==tuple(sheet.shape[1::-1]),(fn,'image size')
    assert len(meta['meta']['layers'])>=4
    slices=meta['meta']['slices']
    assert slices[0]['keys'][0]['pivot']==dict(x=w//2,y=h-4),(fn,'pivot')
    tags=meta['meta']['frameTags']
    assert [i for t in tags for i in range(t['from'],t['to']+1)]==list(range(len(meta['frames']))),(fn,'tag gap or overlap')
    assert np.all(np.isin(sheet[:,:,3],[0,255])),(fn,'blended pixels')
    cells=np.hsplit(sheet,len(meta['frames']))
    alpha=sheet[:,:,3]>0
    ys,xs=alpha.nonzero()
    xs=xs%w
    bounds=(int(xs.min()),int(ys.min()),int(xs.max()),int(ys.max()))
    flags=[]
    if xs.min()<2 or ys.min()<2 or xs.max()>w-3 or ys.max()>h-4:
        flags+=['border '+str(bounds)]
    if ys.max()!=h-5:flags+=['baseline '+str(h-5-ys.max())]
    for t in tags:
        sub=cells[t['from']:t['to']+1]
        if any(not f[:,:,3].max() for f in sub):flags+=['empty frame']
        distinct=len(set(f.tobytes() for f in sub))
        if distinct<=1 and len(sub)>1:flags+=[t['name']+' static']
    rr={'id':stem,'w':w,'h':h,'bounds':bounds,'frames':len(cells),'columns':cols,'layers':len(meta['meta']['layers'])+int(stem.startswith(('B04_', 'B06_'))),'tags':{t['name']:t['to']-t['from']+1 for t in tags},'notes':flags}
    print('%s  %s x %s  %s frames  %s layers  %s  %s'%(stem,w,h,len(cells),len(meta['meta']['layers']),bounds,' '.join(flags) if flags else 'OK'))
    assert not flags,flags
    return rr
if __name__=='__main__':
    files=sorted((root/'Aseprite').glob('*/*.aseprite'))
    if len(sys.argv)>1:files=[p for p in files if p.stem.startswith(tuple(sys.argv[1:]))]
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        res=list(pool.map(cli,files))
    if len(sys.argv)<2:Path('Workshop/test/verify.json').write_text(json.dumps(res,indent=2))
    print('Round trip passed:',len(files),'files,',sum(r['frames'] for r in res),'frames.')

