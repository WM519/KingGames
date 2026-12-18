"""Draw and re-export only the three additional source documents."""
from pathlib import Path
from subprocess import run
from PIL import Image
import os
here=Path(__file__).resolve().parent
root=here.parents[1]
out=here/'p0'
exe=os.environ.get('ASEPRITE','D:/aseprite/Aseprite.v1.3.rc4/aseprite.exe')
for name in ['Aseprite/Actors','Aseprite/Sites','PNG/Actors','PNG/Sites','Sheets','tmp']:
    (out/name).mkdir(parents=True,exist_ok=True)
run([exe,'-b','--script',str(here/'p0.lua')],cwd=root,check=True)
for p in sorted((out/'Aseprite').rglob('*.aseprite')):
    dest=out/'Sheets'/p.stem
    cols=(out/'tmp'/(p.stem+'.csv')).read_text().split()[2]
    run([exe,'-b','--list-tags','--list-slices','--list-layers',str(p),'--sheet-type','rows','--sheet-columns',cols,'--format','json-array','--data',dest.with_suffix('.json').name,'--sheet',dest.with_suffix('.png').name],cwd=out/'Sheets',check=True)
    assert Image.open(dest.with_suffix('.png')).convert('RGBA').tobytes()==Image.open(out/'tmp'/(p.stem+'.png')).convert('RGBA').tobytes()

