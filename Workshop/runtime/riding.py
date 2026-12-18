"""Build only the new ride and purse documents in Aseprite, then check their exports."""
from pathlib import Path
from subprocess import run
import os
from PIL import Image
here=Path(__file__).resolve().parent
root=here.parents[1]
out=here/'v011'
exe=os.environ.get('ASEPRITE','D:/aseprite/Aseprite.v1.3.rc4/aseprite.exe')
for n in ['Aseprite/Actors','Aseprite/UI','PNG/Actors','PNG/UI','Sheets','tmp']:
    (out/n).mkdir(parents=True,exist_ok=True)
run([exe,'-b','--script',str(here/'riding.lua')],cwd=root,check=True)
docs=sorted((out/'Aseprite').rglob('*.aseprite'))
assert {p.stem for p in docs}=={'King_Ride','Queen_Ride','Tide_Pouch'}
for p in docs:
    dest=out/'Sheets'/p.stem
    cols=(out/'tmp'/(p.stem+'.csv')).read_text().split()[2]
    run([exe,'-b','--list-tags','--list-slices','--list-layers',str(p),'--sheet-type','rows','--sheet-columns',cols,'--format','json-array','--data',dest.with_suffix('.json').name,'--sheet',dest.with_suffix('.png').name],cwd=out/'Sheets',check=True)
    with Image.open(dest.with_suffix('.png')) as actual,Image.open(out/'tmp'/(p.stem+'.png')) as expected:
        assert actual.size==expected.size and actual.convert('RGBA').tobytes()==expected.convert('RGBA').tobytes()
    print(p.stem, 'round-trip OK')
