from catalog import *
from concurrent.futures import ThreadPoolExecutor
from collections import Counter
import hashlib,subprocess,numpy as np,csv,os,sys
def check(item):
    src=ART/item['ase']
    out=ART/item['sheet']
    dat=ART/item['json']
    w,h,c,n=(item[x]for x in ('w','h','cols','n'))
    cmd=[str(AEXE),'-b','--list-tags','--list-layers','--list-slices',str(src),'--sheet-type','rows','--sheet-columns',str(c),'--format','json-array','--data',str(dat),'--sheet',str(out)]
    proc=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    assert not proc.returncode,(src,proc.stdout)
    body=json.loads(dat.read_text(encoding='utf8'))
    m=body['meta']; m['image']=out.name
    dat.write_text(json.dumps(body,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    assert m['size']=={'w':c*w,'h':n//c*h}
    assert len(m['layers'])==item['layers'] and len(body['frames'])==n
    assert len(m['slices'])==1
    assert m['slices'][0]['keys'][0]['pivot']==dict(zip(('x','y'),item['pivot'])),(src,m['slices'])
    assert [(s['from'],s['to'],s['name'])for s in m['frameTags']]==[(t['start'],t['start']+t['count']-1,t['key']) for t in item['tags']],src
    item['ms']=[f['duration'] for f in body['frames']]
    for i,f in enumerate(body['frames']):
        assert f['frame']==dict(x=i%c*w,y=i//c*h,w=w,h=h) and 0<f['duration']<=1000
    item['stack']=[l['name'] for l in m['layers']]
    im=Image.open(out).convert('RGBA')
    assert im.size==(c*w,n//c*h)
    assert im.tobytes()==Image.open(TMP/(item['id']+'.png')).convert('RGBA').tobytes(),src
    assert im.crop((0,0,w,h)).tobytes()==Image.open(ART/item['png']).convert('RGBA').tobytes()
    item['colors']=len(im.getcolors(2000000))
    arr=np.asarray(im); masks=arr[:,:,3]
    chunks=[arr[j//c*h:(j//c+1)*h,j%c*w:(j%c+1)*w] for j in range(n)]
    issues=[]
    for t in item['tags']:
        seg=chunks[t['start']:t['start']+t['count']]
        t['duration']=sum(item['ms'][t['start']:t['start']+t['count']])
        if len(seg)>1 and len(set(q.tobytes() for q in seg))==1:issues.append(f"static {t['key']}")
    for j,q in enumerate(chunks):
        a=q[:,:,3]
        assert a.max()>0
        if item['id'] in ('Firmament','First_Watch','Sea_Chart','Inlet','Night_Poster','Square_Poster','Book_Poster'):assert a.min()==255
        else:assert a.min()==0
        if (item['group'] not in ('Scenes','Coast','Covers') or item['id'] in ('Trees','Verge')) and item['id'] not in 'Sea_Chart Inlet Mist Petals Quayside Rain Ripples Snow'.split():
            if item['id'] not in 'Halo Shadows Wind Lightning'.split():assert set(np.unique(a))<=set([0,255]),item['id']
            y,x=np.where(a>0)
            if x.min()==0 or x.max()==w-1 or y.max()==h-1 or y.min()==0:
                issues.append(f'edge{j} ({x.min()},{y.min()},{x.max()},{y.max()})')
            if item['id'] in ('King_Reaction','Queen_Reaction','Palisade','Tool_Rack','Verge','Trees','Moonwell','Tidebell','Breakwater') and y.max()>=item['pivot'][1]:
                issues.append(f'below ground {j} {y.max()}')
        if item['id'] in ('Cloudbank','Pinnacles','Firwood','Orchard'):
            if not np.array_equal(q[:,0],q[:,-1]):issues.append(f'edge mismatch {j}')
        if item['id']=='Causeway':
            for z in chunks:assert np.array_equal(q[:,0],z[:,-1])
        if item['id']=='Palisade' and 6<=j<14:
            old=np.array(Image.open(OLD/'Sheets/Buildings/B02_Palisade.png').convert('RGBA'))
            assert np.array_equal(q,old[:,(j-6)*w:(j-5)*w]),j
        if item['id']=='First_Watch':
            Image.fromarray(q).convert('RGB').save(ART/'Preview'/(item['tags'][j]['key']+'.png'))
    item['sha256']=hashlib.sha256(src.read_bytes()).hexdigest()
    print(f"{item['id']:20} {n:2}f {item['layers']:2}L {item['colors']:6} colors",','.join(issues)[:320])
    item['checks']=issues
    return item
if __name__=='__main__':
    with ThreadPoolExecutor(max_workers=2) as pool: items=list(pool.map(check,specs()))
    manifest=dict(project='暮潮王国 · 守潮之夜',categories=categories,origin='Original pixel art drawn in Aseprite 1.3 via Lua for this workspace, including derived layers of the earlier Tidewatch set.',license='Project artwork. No third-party game sprites. See README.md for use notes.',items=items)
    (ART/'Info'/'assets.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf8')
    print(len(items),'documents',sum(a['n'] for a in items),'frames',sum(a['layers']for a in items),'layers',sum(len(a['tags'])for a in items),'tags')
    assert not any(x['checks']for x in items)

