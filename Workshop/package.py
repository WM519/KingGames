import os,re,tempfile,sys,subprocess,json,zipfile,hashlib
from pathlib import Path
from PIL import Image, ImageChops
from roundtrip import engine,root
from catalog import records
from collections import Counter
zfile=Path('Tidewatch_Aseprite.zip')
paths=sorted([p for p in root.rglob('*') if p.is_file()])
assert len(paths)==110,len(paths)
assert not any(p.name.lower().endswith('.bak') or p.name.startswith('.') for p in paths)
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for p in paths:
 if p.suffix=='.md':
  for link in re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf-8')):
   assert (p.parent/link).exists(),link
 if p.suffix=='.png':
  with Image.open(p) as im:im.verify()
with zipfile.ZipFile(zfile,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
 for p in paths:
  z.write(p,p.as_posix())
with tempfile.TemporaryDirectory(prefix='verify_',dir=Path('Workshop/test')) as tmp:
 with zipfile.ZipFile(zfile,'r') as z:
  assert z.testzip() is None
  assert len(z.namelist())==len(set(z.namelist()))==len(paths)
  assert all(n.startswith(root.as_posix()+'/') and '..' not in n and not n.startswith('/') for n in z.namelist())
  z.extractall(tmp)
 for p in paths:assert digest(p)==digest(Path(tmp)/p),p
 folder=Path(tmp)/root
 index=json.loads((folder/'Info/manifest.json').read_text(encoding='utf8'))
 for doc in index['assets']:
  for k,path in doc['files'].items():
   assert digest(folder/path)==doc['verification']['sha256'][k]
 opts=['--script-param','asepath='+str((folder/'Aseprite').resolve()),'--script','Workshop/inspect.lua']
 run=subprocess.run([engine,'-b']+opts,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,check=True)
 s=run.stdout.decode(errors='replace')
 assert 'Checked\t25' in s, s[:300]
 print(s.splitlines()[-1],'Aseprite sources from extracted copy')
 for f in [folder/'Aseprite/Characters/01_Dawn_King.aseprite',folder/'Aseprite/Buildings/B10_Highwater_Keep.aseprite',folder/'Aseprite/Twilight.aseprite']:
  out=Path(tmp)/(f.stem+'_first.png')
  run=subprocess.run([engine,'-b',str(f),'--frame-range','0,0','--save-as',str(out)],check=True,capture_output=True)
  assert out.exists(),(f.name,run.stdout,run.stderr)
  expected=folder/('Preview/Twilight_native.png' if f.stem=='Twilight' else 'PNG/'+f.parent.name+'/'+f.stem+'.png')
  assert Image.open(out).convert('RGBA').tobytes()==Image.open(expected).convert('RGBA').tobytes(),expected
 print('Extracted assets, metadata, all filenames, source files and first-frame samples passed.')
print('Size',zfile.stat().st_size,'bytes. SHA256',digest(zfile))
print('Documents',Counter(p.suffix for p in paths))
