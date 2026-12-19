"""Build the art ledger from native headers and game atlases; never change originals."""
from pathlib import Path
import hashlib, struct, json, csv
ROOT=Path(__file__).resolve().parents[2]
DOC=ROOT/'Docs'
def read(p):return json.loads(p.read_text(encoding='utf8'))
names={i['id']:i['role'] for i in read(ROOT/'Tidewatch/Info/manifest.json')['assets']}
names.update({i['id']:i['name'] for i in read(ROOT/'FirstNight/Info/assets.json')['items']})
names.update(Bell_Events='潮钟损伤与修复',Builder_Fallback='工匠受击及后撤',Settler_Bow='村民领取弓箭')
names.update(King_Ride='曙光国王疾驰与抛币',Queen_Ride='潮汐女王疾驰与抛币',Tide_Pouch='潮纹钱袋与叠币')
names.update(Outer_Sea='外海与断桥',Amber_Fields='逐风麦田远景',Shore_Find='松脂树与盐晶',Tide_Cleft='潮隙',
             Harbour_Light='港灯与灯室',Sea_Grass='芦苇与海岸花丛',Highwater_Chart='高水岛海图',Chart_Marks='航灯与海图地标')
rows=[]
for base in ['Tidewatch','FirstNight','Workshop/runtime/p0','Workshop/runtime/v011','Workshop/runtime/v012']:
    home=ROOT/base
    for aset in sorted((home/'Aseprite').rglob('*.aseprite')):
        source=aset.read_bytes()
        total,magic,count,w,h=struct.unpack_from('<IHHHH',source)
        assert magic==0xa5e0 and total==len(source)
        atlas=ROOT/'Game/assets/sheets'/(aset.stem+'.png')
        if aset.stem=='Twilight':
            used='合景参考'
        else:
            sheet=next((home/'Sheets').rglob(aset.stem+'.png'))
            info=read(sheet.with_suffix('.json'))
            assert len(info['frames'])==count and atlas.read_bytes()==sheet.read_bytes()
            used=atlas.relative_to(ROOT).as_posix()
        rows.append(['首批' if base=='Tidewatch' else '扩展' if base=='FirstNight' else '补绘 P0' if base.endswith('p0') else '试玩 0.1.1' if base.endswith('v011') else '试玩 0.1.2', names[aset.stem],aset.stem,w,h,count,aset.relative_to(ROOT).as_posix(),used,hashlib.sha256(source).hexdigest()])
assert len(rows)==153 and sum(r[5] for r in rows)==2424
with (DOC/'美术资源清单.csv').open('w',encoding='utf-8-sig',newline='') as output:
    writer=csv.writer(output)
    writer.writerow(['批次','名称','标识','宽','高','帧数','原稿','运行图集或用途','原稿 SHA256'])
    writer.writerows(rows)
print(len(rows),'sources,',sum(r[5]for r in rows),'frames checked')
