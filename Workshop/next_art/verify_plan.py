from data import *
import openpyxl, zipfile, re,hashlib,io
from xml.etree import ElementTree as ET
from collections import Counter
from PIL import ImageFont
p=OUT/'Tidewatch_Art_Plan.xlsx'
with zipfile.ZipFile(p) as z:
 assert z.testzip() is None
 for n in z.namelist():
  if n.endswith('.xml'):ET.fromstring(z.read(n))
for a in assets:
 for key,f in a['files'].items():
  assert hashlib.sha256((ACT/f).read_bytes()).hexdigest()==a['verification']['sha256'][key],f
book=openpyxl.load_workbook(p)
cache=openpyxl.load_workbook(p,data_only=True)
print(book.sheetnames)
main,plan,old,cue,setup=book.worksheets
assert len(book.worksheets)==5 and book.active==main
assert main.max_row==23 and all(main['A'+str(i)].hyperlink for i in range(19,23))
assert plan.max_row==35 and plan.auto_filter.ref=='A4:J35' and str(plan.data_validations.dataValidation[0].sqref)=='I5:I35'
assert len(old._images)==25 and len(cue._images)==11
assert len(set(t[0] for t in tasks))==31
counts=Counter(r[1] for r in plan.iter_rows(min_row=5,values_only=True))
for i in range(13,16):
 v=list(cache.active.iter_rows(min_row=i,max_row=i,values_only=True))[0]
 print(v)
 assert counts[v[0]]==v[1]==v[4] and v[5]==v[2]==v[3]==0
assert sum(q.value for q in old['H'][4:])==464
for i,k in enumerate(cues):
 c,t,a,*_=k
 act=lib[c]
 rec=json.loads((ACT/act['files']['json']).read_text(encoding='utf8'))
 node=next(o for o in rec['meta']['frameTags'] if o['name']==t)
 idx=node['from']+a-1
 dur=sum(f['duration'] for f in rec['frames'][node['from']:idx])
 assert cue.cell(i+5,5).value==idx+1 and cue.cell(i+5,6).value==dur and cue.cell(i+5,7).value==rec['frames'][idx]['duration']
print('Verified tags, frames, durations, 36 pictures and status formulas, unchanged files.')
# Compare estimated wrapped text with the available row height.
f=ImageFont.truetype('C:/Windows/Fonts/msyh.ttc',14)
mb=ImageFont.truetype('C:/Windows/Fonts/msyhbd.ttc',14)
for s in [plan,old,cue,setup]:
 for row in s.iter_rows(min_row=5):
  for c in row:
   if not isinstance(c.value,str) or not c.value:continue
   limit=s.column_dimensions[c.column_letter].width*7-20
   n=1;pix=0;ff=mb if c.font.bold else f
   for a in c.value:
    cw=ff.getlength(a)
    if pix+cw>limit or a=='\n':n+=1;pix=0
    pix+=cw
   approx=n*20+4
   if approx>float(s.row_dimensions[c.row].height)*4/3:print('Check wrap',s.title,c.coordinate,c.value,n,limit)
for n in (old,cue):
 assert all(im.anchor._from.row==i+4 and im.anchor._from.col==0 for i,im in enumerate(n._images))
print('Correct image offsets.');print('all checks passed')
