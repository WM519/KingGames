from PIL import Image,ImageDraw,ImageChops
from pathlib import Path
from roundtrip import root,engine
import numpy as np
import json,subprocess
target=root/'Preview'
src=root/'Aseprite/Twilight.aseprite'
temp=Path('Workshop/test')
reopen=temp/'scene_reload.png'
metafile=temp/'scene_reload.json'
args=['-b','--list-layers','--list-tags','--list-slices',str(src),'--sheet',str(reopen),'--sheet-type','horizontal','--format','json-array','--data',str(metafile)]
subprocess.run([engine]+args,check=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
im=Image.open(reopen).convert('RGBA')
ref=Image.open(temp/'Twilight_sheet.png').convert('RGBA')
assert im.tobytes()==ref.tobytes()
assert im.getextrema()[3]==(255,255)
meta=json.load(open(metafile))
assert len(meta['frames'])==16 and all(a['duration']==150 for a in meta['frames'])
assert len(meta['meta']['layers'])==29
assert all(tag['name']=='Dusk' and tag['from']==0 and tag['to']==15 for tag in meta['meta']['frameTags'])
print('Twilight.aseprite',im.size,len(meta['meta']['layers']),'layers',len(meta['frames']),'frames')
frames=[im.crop((1024*i,0,1024*(i+1),512)).convert('RGB') for i in range(16)]
assert Image.open(target/'Twilight_native.png').convert('RGB').tobytes()==frames[0].tobytes()
frames[0].resize((2048,1024),Image.Resampling.NEAREST).save(target/'Twilight.png',optimize=True)
for i in range(16):
    a,b=np.asarray(frames[i]),np.asarray(frames[(i+1)%16])
    print(i,'difference',round(np.mean(np.abs(a.astype(int)-b)),3))
    assert 0.7 < np.mean(np.abs(a.astype(int)-b)) < 4.5
    if i<8:assert np.all(a[295:385,292:468]==np.asarray(frames[i+8])[295:385,292:468])
# The preview is quantised once using a shared palette so that sky colours do not flash.
p=frames[0].quantize(256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
gif=[fr.quantize(palette=p,dither=Image.Dither.NONE) for fr in frames]
gif[0].save(target/'Twilight.gif',save_all=True,append_images=gif[1:],duration=150,loop=0,disposal=1,optimize=False)
with Image.open(target/'Twilight.gif') as loaded:
    assert loaded.n_frames==16 and loaded.info['loop']==0
    for i,a in enumerate(gif):
        loaded.seek(i)
        assert loaded.convert('RGB').tobytes()==a.convert('RGB').tobytes()
        assert loaded.info['duration']==150
    loaded.seek(0)
    loaded.convert('RGB').save(temp/'gif.png')
print('Verified GIF', (target/'Twilight.gif').stat().st_size)
