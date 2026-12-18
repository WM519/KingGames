from data import *
from PIL import Image,ImageDraw,ImageFont
from functools import lru_cache
DARK='#15172c'
MID='#21213a'
GOLD='#ffd38d'
CREAM='#fff0d0'
MINT='#98dbc3'
PALE='#d0cee0'
BLU='#aaa9c8'
@lru_cache(None)
def font(size,kind='regular'):
    return ImageFont.truetype('C:/Windows/Fonts/'+dict(regular='msyh.ttc',bold='msyhbd.ttc',head='STZHONGS.TTF',mono='consolab.ttf')[kind],size)
W,H=1520,1076
out=Image.new('RGBA',(W,H),DARK)
d=ImageDraw.Draw(out)
def label(x,y,s,sz,col,kind='regular',a='lm',w=1600):
    f=font(sz,kind)
    bounds=d.textbbox((x,y),s,font=f,anchor=a)
    assert bounds[2]<W and bounds[0]>=0 and bounds[2]-bounds[0]<=w,(s,bounds,w)
    d.text((x,y),s,font=f,anchor=a,fill=col)
def h(y,c='#454159',x=44,X=1476):
    d.line((x,y,X,y),fill=c,width=1)
def img(k,num,cx,base,mag):
    im=frame(k,num)
    w,H=im.size
    out.alpha_composite(im.resize((w*mag,H*mag),Image.Resampling.NEAREST),(cx-(w*mag)//2,base-(H-4)*mag))
label(46,53,'暮潮王国  /  首夜还要补什么',42,CREAM,'head')
label(46,107,'中间三格取自现有动画。金框标出建议触发帧，右侧是下一步需要拆分或新画的素材。',21,PALE)
label(1470,53,'TIDEWATCH    /    ART NOTES',20,GOLD,'mono','rm')
h(142,'#745666')
for x,txt in [(49,'玩法'),(292,'已有动作'),(957,'接下来要画')]:
    label(x,173,txt,20,MINT,'bold')
guide=[
('01','Give','投币招募',[6,7,12],'手中金币 → 地面拾取物','拆出金币，补钱袋和付费槽','第 7 帧可交给独立金币。若保留原有轨迹，','改在第 12 帧交接，避免出现两枚金币。'),
('04','Strike','修建木墙',[5,6,7],'挥锤 → 施工进度','补地桩、木架、破损和残骸','现成木墙可作完工状态。落锤时加木屑，','用同一副木架表现初建和维修。'),
('03','Shoot','弓手防守',[5,7,8],'拉弓 → 箭离弦','拆出飞箭，补命中闪光','第 7 帧开始，弓上已经没有箭。此时发射，','等飞箭真正碰到目标，再播放命中特效。'),
('12','Hook','敌兵攻墙',[4,5,6],'挥钩 → 墙体受损','补敌兵受击、退场和掉落','第 5–6 帧可以试做挥钩判定。打中墙再掉','木屑，敌兵被击退时另用碎壳或掉币。')]
for i,(code,tag,topic,rel,caption,title,l1,l2) in enumerate(guide):
    y=200+i*195
    if i%2==0:d.rectangle((32,y,1488,y+184),fill=MID)
    label(49,y+39,topic,29,CREAM,'bold')
    label(49,y+85,lib[code]['role']+' · '+tag,18,BLU)
    label(49,y+134,caption,18,MINT,w=235)
    for j,fr in enumerate(rel):
        n,ms,dur=moment(code,tag,fr)
        u=293+j*209
        cx=u+98; bottom=y+129
        d.rectangle((u,y+6,u+198,y+177),fill='#39354f',outline=GOLD if j==1 else '#423e5e',width=2 if j==1 else 1)
        d.rectangle((u+2,y+7,u+196,bottom),fill='#50455e' if j==1 else '#46435e')
        for q in range(122):
            color=tuple(round(m+(end-m)*(q/122)**1.5) for m,end in zip((51,49,81) if j!=1 else (82,55,77),(146,99,103) if j==1 else (101,90,118)))
            d.line((u+2,y+8+q,u+196,y+8+q),fill=color)
        h(bottom,'#c58968',u+2,u+196)
        img(code,n,cx,bottom,1 if code=='01' else 2)
        label(cx,y+153,'帧 '+str(fr)+'   ·   '+str(ms)+' ms',18,GOLD if j==1 else PALE,'bold' if j==1 else 'regular','mm',186)
    label(957,y+42,title,25,GOLD,'bold',w=501)
    label(957,y+92,l1,20,PALE,w=507)
    label(957,y+129,l2,20,PALE,w=507)
h(993,'#625166')
label(48,1032,'帧号从每段动作的第 1 帧算起，时间按原始帧长累加。触发点为制作建议，尚未写入游戏。',19,BLU)
out.convert('RGB').save(OUT/'First_Night.png',optimize=True)

