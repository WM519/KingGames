from pathlib import Path
from PIL import Image
import numpy as np
im=Image.open('Workshop/test/B10_Highwater_Keep_sheet.png').convert('RGBA')
op=im.crop((384*16,0,384*17,320))
a=np.array(op)
M=a[:,:,3]>0
proof=Image.new('RGBA',(480,164),'#8c8bae')
for k,f in enumerate(sorted(Path('Workshop/test').glob('0[12]*_sheet.png'))):
    S=np.array(Image.open(f).convert('RGBA'))
    x=192-56
    p=M[232:320,x:x+112]
    tests=[int(np.sum(p & (s[:,:,3]>0))) for s in np.hsplit(S,36)]
    print(f.stem,tests)
    assert not any(tests)
    z=Image.fromarray(np.hsplit(S,36)[0])
    proof.alpha_composite(z,(k*240+64,76))
    proof.alpha_composite(op.crop((72,156,312,320)),(k*240,0))
proof.resize((1440,492),Image.Resampling.NEAREST).save('Workshop/test/fit.png')
