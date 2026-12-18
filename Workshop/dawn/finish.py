from catalog import *
import csv,zipfile,ast,hashlib
items=inventory()
assert len(items)==len(list((ART/'Aseprite').rglob('*.aseprite')))==114
ids={a['id'] for a in items}
mapping="""First_Watch
Firmament Celestial First_Watch
Causeway Verge
Cloudbank Pinnacles Firwood Orchard Trees
Gold Burst
Purse Cost
Settler Tools Tool_Rack King_Reaction Queen_Reaction
Palisade Debris
Palisade
Arrow Burst
Hook_Reaction Gold
King_Reaction Queen_Reaction Crowns
Alarm Signals
Outcome Night_Title
Rampart
Tower_Split Tower_Garrison
Wheat Supplies
Pine_Felling Alder_Felling
Settler
Mare_Rest Stag_Rest
Glimmer_Thief Shell_Warden
Knight_Arms Archer_Fallback Pike_Fallback
Merchant_Delivery Hare Copper_Hart Bristleback Forage
Inlet Ripples Footfall Halo Shadows
Menu_Frame Panel Buttons Keyboard Gamepad Mouse Toggles
Twin_HUD Coop_Sigils Purse
Shipwright Corsair Quayside Skiff Archipelago Sea_Chart Waymarks
Salt_Marsh Salt_Path Calendar_Trees Season_Path Rain Snow Mist Lightning Petals Wind
Moonray Bastion_Crab Abyss_Regent
Foxfire Fox_King Fox_Queen White_Stag Night_Mare Fox_Shrine Waystone Keepsakes
Menu_Frame Night_Poster Square_Poster Book_Poster""".splitlines()
plan=[ast.literal_eval(l.rstrip().rstrip(',')) for l in (HERE.parent/'next_art/data.py').read_text(encoding='utf8').splitlines() if l.startswith(("('A0","('A1","('M0","('M1","('C0"))]
assert len(plan)==len(mapping)==31,len(plan)
read="""# 暮潮王国 · 守潮之夜

[浏览全部素材和动作](index.html) · [夜景](Preview/Night.png) · [动画索引](Info/Animations.csv)

本批包含 114 个 Aseprite 文档、1744 帧、483 个图层和 466 个标签。标签包含静态状态。以项目原创的暮潮王国为基础，在 Aseprite 中用 Lua 绘制和合成。未提取商业游戏资源。

## 编辑与摆放

- 从 Aseprite 目录打开分层源稿。PNG 是首帧，Sheets 提供等格图集和 Aseprite JSON。Info/assets.json 记录画布、图层、逐帧毫秒和原点。CSV 帧号从 1 开始，JSON 从 0 开始。
- 按目标位置减去 pivot 放置左上角。First_Watch 的地面在第 370 像素坐标。Twin_HUD 使用相同的 864 × 486 画布。界面留白用于另排文字，双人钱袋和徽章分层。
- Causeway 六块可横接。Salt_Path 最后一帧从普通岸边过渡至盐岸，反向时水平翻转。海湾、雾和盐沼可横向平铺，雨雪、飘落物和涟漪可双向平铺。
- Weather 下 Snow_ 前缀为首批建筑积雪，按 B01 至 B12 顺序对应 Camp、Wood、Stone、Tower、Bowyer、Forge、Lodge、Mill、Hall、Keep、Slip、Cape。与建筑左上角对齐，磨坊积雪放在叶片后面。
- 三种封面都含标题和无字版。背景来自分层合景 First_Watch 的夜间帧。Preview 内另有两倍尺寸导出。尺寸按通用展示比例选定，未按商店模板验收。
- 这是美术包。水面倒影为预绘效果，界面、战斗、存档与联机仅提供图像和动作。以下列出原计划各项的主要文件名。

## 计划对应表

| 编号 | 需求 | 主要源稿 |
|---|---|---|
"""
for row,m in zip(plan,mapping):
 assert set(m.split())<=ids
 read+=f'| {row[0]} | {row[2]} | {m} |\n'
(ART/'README.md').write_text(read,encoding='utf8')
with (ART/'Info/Animations.csv').open('w',encoding='utf-8-sig',newline='') as f:
 w=csv.writer(f);w.writerow('分类 名称 文件 标签 状态 首帧 末帧 逐帧毫秒 原点X 原点Y'.split())
 for a in items:
  assert not a['checks']
  assert hashlib.sha256((ART/a['ase']).read_bytes()).hexdigest()==a['sha256']
  im=Image.open(ART/a['sheet']).convert('RGBA')
  if a['group']=='Covers':
   for i,t in enumerate(a['tags']):
    x,y=a['w'],a['h'];im.crop((x*i,0,x*i+x,y)).resize((x*2,y*2),Image.Resampling.NEAREST).save(ART/'Preview'/(a['id']+'_'+t['key']+'_2x.png'))
  for t in a['tags']:
   i=t['start'];j=i+t['count'];w.writerow([categories[a['group']],a['name'],a['ase'],t['key'],t['cn'],i+1,j,' '.join(map(str,a['ms'][i:j])),*a['pivot']])
html="""<!doctype html><html lang=zh-CN><meta charset=utf-8><meta name=viewport content="width=device-width, initial-scale=1"><title>守潮之夜 · 美术图鉴</title><style>
body{margin:auto;max-width:1150px;padding:4vw;background:#0c1525;color:#eee4cd;font:16px/1.7 'Microsoft YaHei',sans-serif}a{color:#efc67a;text-decoration:none}header{display:flex;align-items:center;justify-content:space-between}h1,h2{font-family:serif}nav a{display:inline-block;padding:6px 15px 6px 0}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(295px,100%),1fr));gap:16px}article{background:#152338;padding:14px;border:1px solid #354359;border-radius:8px}canvas,img{width:100%;image-rendering:pixelated}canvas{background:linear-gradient(#283954,#496077);display:block;margin:10px 0}select,button{padding:6px;color:#fff;background:#203249;border:1px solid #576883;border-radius:4px}small{color:#abc0cd}h2{margin-top:44px;border-bottom:1px solid #435166}article a{margin-right:15px;font-size:14px}</style>
<header><h1>守潮之夜</h1><a href="README.md">素材说明 ↗</a></header><img src="PNG/Covers/Night_Poster.png"><p>暮潮王国　 /　114 份源稿　·　466 个动作与状态</p><nav>"""
for g,title in categories.items():html+=f'<a href="#{g}">{title}</a>'
html+='</nav>'
for g,title in categories.items():
 html+=f'<h2 id="{g}">{title}　<a href="#">↑</a></h2><section>'
 for i,a in enumerate(items):
  if a['group']!=g:continue
  opts=''.join(f"<option>{t['cn']} · {t['count']} 帧</option>" for t in a['tags'])
  html+=f"""<article><b>{a['name']}</b>　<small>{a['w']} × {a['h']}　{a['layers']} 层</small><canvas width="576" height="324" data-i="{i}"></canvas><select>{opts}</select> <button>暂停</button><br><a href="{a['ase']}" download>Aseprite</a><a href="{a['png']}">首帧</a><a href="{a['sheet']}">图集</a><a href="{a['json']}">JSON</a></article>"""
 html+='</section>'
html+='<script>const data='+json.dumps(items,ensure_ascii=False)+""";
const io=new IntersectionObserver(entries=>entries.forEach(e=>e.target.run(e.isIntersecting)));
document.querySelectorAll('canvas').forEach(c=>{
const a=data[c.dataset.i],s=c.nextElementSibling,b=s.nextElementSibling,ctx=c.getContext('2d'),im=new Image();
let active=false,play=true,j=0,timer;
function paint(){clearTimeout(timer);if(!active||!im.naturalWidth)return;
const t=a.tags[s.selectedIndex],i=t.start+j,r=Math.min(9,552/a.w,304/a.h),scale=r>1?Math.floor(r):r,w=a.w*scale,h=a.h*scale;
ctx.imageSmoothingEnabled=false;ctx.clearRect(0,0,576,324);ctx.drawImage(im,i%a.cols*a.w,Math.floor(i/a.cols)*a.h,a.w,a.h,(576-w)/2,(324-h)/2,w,h);
b.hidden=t.count===1;if(play&&t.count>1)timer=setTimeout(()=>{j=(j+1)%t.count;paint()},a.ms[i])}
im.onload=paint;s.onchange=()=>{j=0;paint()};b.onclick=()=>{play=!play;b.textContent=play?'暂停':'播放';paint()};c.run=v=>{active=v;if(v&&!im.src)im.src=a.sheet;paint()};io.observe(c)});
</script></html>"""
(ART/'index.html').write_text(html,encoding='utf8')
root=ROOT/'README.md'
intro="""# 暮潮王国 · 美术合集

[守潮之夜图鉴](FirstNight/index.html) · [31 项美术清单](FirstNight/README.md) · [首批图鉴](Tidewatch/index.html)

两批共 139 份 Aseprite 源稿，2208 帧。请解压后打开图鉴，保留目录结构。仅含美术素材。

"""
if '139 份' not in root.read_text(encoding='utf8'):root.write_text(intro+root.read_text(encoding='utf8').replace('# 暮潮王国','## 首批素材',1),encoding='utf8')
for name,folders in [('FirstNight_Aseprite',[ART]),('Tidewatch_All_Art',[ART,OLD])]:
 path=ROOT/(name+'.zip')
 with zipfile.ZipFile(path,'w',zipfile.ZIP_DEFLATED,compresslevel=4) as z:
  if len(folders)>1:z.writestr('README.md',intro)
  for folder in folders:
   for p in folder.rglob('*'):
    if p.is_file():z.write(p,p.relative_to(ROOT))
 with zipfile.ZipFile(path) as z:
  assert z.testzip() is None
  for f in z.namelist():
   if f!='README.md':assert z.read(f)==(ROOT/f).read_bytes()
  print(name,path.stat().st_size,sum(f.endswith('.aseprite') for f in z.namelist()))