from catalog import *
from names import layers_zh,pal_names
from collections import defaultdict
import re,sys,os,csv,hashlib,base64,io
from datetime import date
items=records()
db={i['id']:i for i in items}
scene={'id':'Twilight','code':'Twilight','title':'暮潮河岸','group':'Scene','w':1024,'h':512,'n':16,'layers':29,'ase':'Aseprite/Twilight.aseprite','png':'Preview/Twilight_native.png','tags':[{'title':'黄昏','key':'Dusk','a':0,'b':15}],'ms':[150]*16,'pivot':{'x':512,'y':380}}
records_all=items+[scene]
db['Twilight']=scene
info=root/'Info'
def sha(fn):
 return hashlib.sha256((root/fn).read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf8'))
qa=load(info/'raster-report.json')
assert qa['ok'] and len(qa['assets'])==53 and all((root/a['path']).exists() for a in qa['assets'])
appearance={a['path']:a for a in qa['assets']}
assert 'OK = true' in (test/'godot.txt').read_text(encoding='utf-8')
tsv=(test/'structure.tsv').read_text(encoding='utf-8').splitlines()
layers=defaultdict(list)
for line in tsv:
 id,name,visible,n,distinct,opacity=line.split('\t')
 zh=layers_zh[db[id]['code']].split('|')[len(layers[id])]
 layers[id].append(dict(name=name,zh=zh,visible=visible=='1',cels=int(n),unique_images=int(distinct)))
assert all(len(layers[q['id']])==q['layers'] for q in records_all)
with (info/'Layers.csv').open('w',encoding='utf-8-sig',newline='')as f:
 wr=csv.writer(f)
 wr.writerow(['素材','英文文件名','图层顺序（从底到顶）','Aseprite 图层名','中文用途','默认显示','非空帧数','独立图像数'])
 for q in records_all:
  for k,l in enumerate(layers[q['id']],1):
   wr.writerow([q['title'],q['id'],k,l['name'],l['zh'],'显示' if l['visible'] else '隐藏',l['cels'],l['unique_images']])
with (info/'Animations.csv').open('w',encoding='utf-8-sig',newline='')as f:
 wr=csv.writer(f)
 wr.writerow(['素材','英文文件名','动画名','标签','Aseprite 首帧','Aseprite 末帧','帧数','总时长（毫秒）','单帧画布宽','单帧画布高','锚点 X','锚点 Y','图集列数','每帧毫秒数'])
 for q in records_all:
  for t in q['tags']:
   ms=q['ms'][t['a']:t['b']+1]
   wr.writerow([q['title'],q['id'],t['title'],t['key'],t['a']+1,t['b']+1,len(ms),sum(ms),q['w'],q['h'],q['pivot']['x'],q['pivot']['y'],q.get('cols',''),' '.join(map(str,ms))])
# Label the shared palette and preserve the Aseprite RGBA header and transparent first slot.
path=info/'Tidewatch.gpl'
pal=path.read_text(encoding='utf8').splitlines()
assert len(pal)==132
colours=[tuple(map(int,y.split()[:4])) for y in pal[3:]]
pal[3]=pal[3].split('\t')[0]+'\tTransparent'
for i in range(128):pal[i+4]=pal[i+4].split('\t')[0]+'\t'+pal_names[i//8]+' '+str(i%8+1)
path.write_text('\n'.join(pal)+'\n',encoding='utf8')
lib=load(test/'verify.json')
assert len(lib)==24 and all(not r['notes'] for r in lib)
created='2026-12-17'
manifest={'schema_version':1,'project':'Tidewatch / 暮潮王国','created_at':created,'art_direction_brief':'README.md','source_record':'Info/Provenance.md','palette':'Info/Tidewatch.gpl','assets':[]}
for rec in records_all:
 id=rec['id']; is_scene=id=='Twilight'
 rootfile=rec['ase']
 src={'kind':'AI-assisted original pixel art','url_or_tool':'Aseprite 1.3-rc4-dev, Lua 5.4, Codex','creator':'Codex for this workspace','created_at':created,'license':'Original work for this project. No third-party game asset licence is conveyed. See Info/Provenance.md.','attribution':'No third-party art incorporated.','prompt_or_source_record':'Info/Provenance.md'}
 names={k:rec[k] for k in ('ase','png','sheet','json') if k in rec}
 assert all((root/n).is_file() for n in names.values())
 if not is_scene:
  q=next(q for q in lib if q['id']==id)
  assert (q['w'],q['h'],q['frames'],q['layers'],q['columns'])==(rec['w'],rec['h'],rec['n'],rec['layers'],rec['cols'])
  assert [(l['name'])for l in layers[id] if l['visible']]==[l['name'] for l in load(root/rec['json'])['meta']['layers']]
 else:names.update(gif='Preview/Twilight.gif',large='Preview/Twilight.png')
 dims=f"{rec['w']}x{rec['h']}"
 manifest['assets'].append({'id':id,'role':rec['title'],'type':rec['group'],'path':rec['png'],'files':names,'status':'checked',
  'technical':{'dimensions':dims,'alpha':not is_scene,'color_mode':'RGBA','sheet_columns':rec.get('cols'),'anchor':rec['pivot'],'anchor_origin':'top-left, pixel coordinates','frames':rec['n'],'layers':layers[id],'duration_ms':rec['ms'],'tags_0_based':rec['tags'],'filtering':'nearest','mipmaps':False,'collision':'not supplied'},
  'visual_locks':['side view','integer pixels','top left light','shared ground line' if not is_scene else 'landscape'],
  'source':src,'verification':{'native_scale_reviewed':True,'in_engine_reviewed':False,'godot_4_8_headless_readback':not is_scene,'reopened_in_aseprite':True,'technical_checks_passed':True,'approved_by':'Codex technical review','sha256':{k:sha(n)for k,n in names.items()}}})
(info/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
print('Verified',len(manifest['assets']),'documents',sum(x['layers'] for x in records_all),'layers',sum(x['n'] for x in records_all),'frames')
# Check every data URI decoded from the shipped offline page, independent of browser tests.
doc=(root/'index.html').read_text(encoding='utf8')
payload=json.JSONDecoder().raw_decode(doc.split('const assets=',1)[1])[0]
assert len(payload)==25
def decode(s):return Image.open(io.BytesIO(base64.b64decode(s.split(',')[1]))).convert('RGBA')
for a in payload:
 r=db[a['id']]
 for field in ('ase','w','h','n','ms','tags','layers'):
  assert r[field]==a[field],(a['id'],field)
 if a['code']=='Dusk':
  scene_sheet=decode(a['data'])
  native=Image.open(test/'Twilight_sheet.png').convert('RGBA')
  for j in range(16):
   u=j%4*1024;v=j//4*512
   assert native.crop((j*1024,0,j*1024+1024,512)).tobytes()==scene_sheet.crop((u,v,u+1024,v+512)).tobytes()
 else:
  for field in ('png','sheet','json','cols'):
   assert r[field]==a[field]
  assert decode(a['data']).tobytes()==Image.open(root/a['sheet']).convert('RGBA').tobytes()
  native=spr(a)
  assert decode(a['thumb']).tobytes()==native.crop(native.getbbox()).tobytes()
assert not re.search(r'(?:src|href)="https?://',doc)
assert '@@' not in doc
(test/'viewer.js').write_text(doc.split('<script>')[1].split('</script>')[0],encoding='utf-8')
print('Offline copy matches every file and 464 frames')

