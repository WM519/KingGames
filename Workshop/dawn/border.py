from pathlib import Path
from PIL import Image
import numpy as np
def scan():
 for p in sorted(Path('Workshop/dawn/tmp').glob('*.csv')):
  w,h,c,n,x,y,l=map(int,p.read_text().splitlines()[0].split())
  if p.stem in ['Celestial','Pinnacles','Cloudbank','Orchard','Firwood','Causeway','Firmament','First_Watch']:continue
  a=np.asarray(Image.open(p.with_suffix('.png')).convert('RGBA'))[:,:,3]
  issues=[]
  for i in range(n):
   r=a[i//c*h:i//c*h+h, i%c*w:i%c*w+w]
   v,u=np.nonzero(r)
   if not len(v) or u.min()==0 or u.max()>=w-1 or v.min()==0 or v.max()>=h-1 or (y==h-4 and v.max()>=y and p.stem!='Arrow'):issues.append((i,(int(u.min()),int(v.min()),int(u.max()),int(v.max()))))
  if issues:print(p.stem,len(issues),issues[:10])
if __name__=='__main__':scan()
