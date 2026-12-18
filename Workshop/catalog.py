from pathlib import Path
import json
from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageChops
root=Path('Tidewatch')
preview=root/'Preview'
test=Path('Workshop/test')
colors=['#14172B','#29263D','#494462','#A07484','#EDAD77','#FFE6B8','#D5CFE1','#97C5BB']
ink,slate,iron,muted,amber,ivory,white,sea=colors
labels={
'01':('曙光国王','绯红披风与太阳徽章。深色战马在疾驰时收拢四蹄。'),
'02':('潮汐女王','披风绣有弯月。白鹿和骑手可以分层改色，投币时金币也能单独隐藏。'),
'03':('林地弓手','红翎绿兜帽。射箭时先抬弓，再把弓弦拉到脸侧。'),
'04':('赤巾工匠','系皮围裙的锻工。挥锤第 6 帧落锤，可搭配铁匠铺。'),
'05':('日徽骑士','举盾时前移重心，红底金纹与国王的披风呼应。'),
'06':('青旗枪兵','长枪从直立转入平刺。画布右侧为突刺预留了空间。'),
'07':('麦田农夫','背篓随步伐起伏，收割时镰刃从高处扫向近地面。'),
'08':('行囊旅人','肩上挑着打补丁的布包，伸手动作可用于招募。'),
'09':('王室司库','佩单片眼镜，拿着账簿，抛起金币时币面会翻转。'),
'10':('提灯守夜人','铜钩悬着风灯。举灯时，几点火花绕着灯芯飘动。'),
'11':('驮驴行商','驮驴背着卷毯、货箱和小袋。挥手时仍牵着缰绳。'),
'12':('潮壳钩兵','身披螺壳的六足敌兵，用前螯挥出铜钩。'),
'B01':('旅人营地','帆布帐篷、野炊锅和篝火。可独立调整火焰与帐灯。'),
'B02':('尖木栅墙','交叉木撑和双层绳结，配青色旗帜与火把。'),
'B03':('石砌城墙','石垛下有射孔与两支火把，红旗和常春藤各自分层。'),
'B04':('林哨箭塔','有一层默认隐藏的弓手。打开 Archer 图层可显示驻军。'),
'B05':('弓箭铺','双箭招牌、红白遮篷、挂弓、箭筒与练习靶。'),
'B06':('铁匠铺','炉火与烟囱各自循环。打开隐藏的 Smith 图层可显示工匠和火星。'),
'B07':('水车农庄','右侧水轮随水流转动，麦穗、飞沫、烟囱分层。'),
'B08':('风车磨坊','四叶帆的 16 帧组成四分之一圈。叶片等形，接续时连续转动。'),
'B09':('钟楼议事厅','高悬的铜钟左右摆动，钟盘、露台花箱与旗帜分层。'),
'B10':('双塔王城','选择「开门」可看到透明门洞。两位君主各自居中时，披风和鹿角都能通过。'),
'B11':('潮港船坞','船台上正在装配长船，主帆、船身和前排脚手架可以分开调整。'),
'B12':('海岬灯塔','灯室中的光扫过窗格，塔身使用螺旋红纹。')}
tags={'Idle':'待机','Walk':'行走','Gallop':'疾驰','Give':'投币','Shoot':'射箭','Strike':'挥锤','Guard':'举盾','Thrust':'突刺','Reap':'收割','Ask':'伸手','Coin':'抛币','Kindle':'举灯','Greet':'招手','Skitter':'疾行','Hook':'挥钩','Loop':'循环','Turn':'转动','Closed':'闭闸','Raise':'升闸','Open':'开门','Lower':'落闸','Beacon':'扫光','Dusk':'黄昏'}
def records():
    info=[]
    for group in ('Characters','Buildings'):
        for path in sorted((root/'Sheets'/group).glob('*.json')):
            name=path.stem
            code=name.split('_')[0]
            m=json.loads(path.read_text(encoding='utf-8'))
            f=m['frames']
            prop=m['meta']
            asset={
                'id':name, 'code':code, 'group':group,
                'title':labels[code][0],'about':labels[code][1],
                'w':f[0]['frame']['w'],'h':f[0]['frame']['h'],
                'n':len(f),'cols':prop['size']['w']//f[0]['frame']['w'],'layers':len(prop['layers'])+(1 if code in ('B04','B06') else 0),
                'pivot':prop['slices'][0]['keys'][0]['pivot'],
                'ms':[cell['duration'] for cell in f],
                'tags':[{'key':q['name'],'title':tags[q['name']],'a':q['from'],'b':q['to']} for q in prop['frameTags']],
                'png':f'PNG/{group}/{name}.png', 'sheet':f'Sheets/{group}/{name}.png','json':f'Sheets/{group}/{name}.json',
                'ase':f'Aseprite/{group}/{name}.aseprite',
            }
            info.append(asset)
    return info
def F(size,role='body'):
    name={'body':'msyh.ttc','bold':'msyhbd.ttc','serif':'STZHONGS.TTF','poem':'STKaiti.ttf','mono':'consola.ttf','cap':'consolab.ttf','classic':'georgia.ttf'}[role]
    return ImageFont.truetype('C:/Windows/Fonts/'+name,size)
def nearest(im,scale):
    return im.resize((im.width*scale,im.height*scale),Image.Resampling.NEAREST)
def blend(a,b,p):
    from PIL.ImageColor import getrgb
    return tuple(round(m+(n-m)*p) for m,n in zip(getrgb(a),getrgb(b)))
def spr(rec,idx=0):
    im=Image.open(root/rec['sheet']).convert('RGBA')
    u,v=idx%rec['cols']*rec['w'],idx//rec['cols']*rec['h']
    return im.crop((u,v,u+rec['w'],v+rec['h']))
def medallion():
    knight=spr(records()[4])
    x,y=25+16,39+8
    badge=knight.crop((x-9,y-10,x+10,y+13))
    mask=Image.new('L',badge.size,0)
    ImageDraw.Draw(mask).polygon([(0,2),(9,0),(17,1),(18,8),(17,13),(14,18),(9,22),(3,18),(0,12)],fill=255)
    badge.putalpha(mask)
    return badge
def spaced(d,x,y,txt,font,fill,gap=2,anchor='lm'):
    if anchor=='mm':
        w=sum(font.getlength(a) for a in txt)+gap*(len(txt)-1)
        x-=w*.5
    for a in txt:
        d.text((round(x),y),a,font=font,anchor='lm',fill=fill)
        x+=font.getlength(a)+gap
def header(canvas,title,subtitle,tag):
    draw=ImageDraw.Draw(canvas)
    w=canvas.width
    emblem=nearest(medallion(),3)
    canvas.alpha_composite(emblem,(61,43))
    spaced(draw,141,75,title,F(43,'serif'),ivory,3)
    draw.text((552,79),subtitle,font=F(20,'body'),fill='#B4B1C4',anchor='lm')
    spaced(draw,w-346,76,tag,F(19,'cap'),amber,3)
    draw.line((58,134,w-58,134),fill='#665264',width=2)
    draw.line((58,134,169,134),fill=amber,width=2)
    for xx in (58,169,w-58):draw.polygon([(xx,130),(xx+4,134),(xx,138),(xx-4,134)],fill=amber)
def stage(canvas,x,y,X,Y,base,group,seed):
    import random
    rng=random.Random(seed)
    W=(X-x)//2
    H=(Y-y)//2
    bg=Image.new('RGBA',(W,H))
    dr=ImageDraw.Draw(bg)
    for j in range(H):
        if j<(base-y)//2:
            t=j/((base-y)//2)
            ramp=blend('#272842' if group==1 else '#302c47','#ae7680' if group==1 else '#d7987a',round((t**1.6)*37)/37)
        else:ramp=ink
        dr.line((0,j,W,j),fill=ramp)
    g=(base-y)//2
    for i in range(W//25):
        u=rng.randint(0,W-2)
        v=rng.randint(2,max(3,H//3))
        dr.point((u,v),fill=rng.choice(['#67517a','#b29ab2','#796183','#6e5a7d']))
    for i in range(2):
        col=['#765474','#543f60'][i] if group==1 else ['#ac7076','#80576b'][i]
        pts=[(0,g)]
        xx=0
        offset=[17,8][i]
        while xx<=W+55:
            v=g-offset-rng.randint(0,15)
            pts.append((xx,v))
            xx+=rng.randint(13,41)
        pts.append((W+1,g))
        dr.polygon(pts,fill=col)
    dr.line((0,g,W,g),fill='#ffc078')
    dr.line((0,g+1,W,g+1),fill='#8f555b')
    for j in range(W//6):
        xx=rng.randint(0,W)
        dr.line((xx,g+rng.randint(2,3),xx+rng.randint(1,7),g+2),fill=rng.choice(['#55384f','#492f46','#79505a']))
    canvas.alpha_composite(nearest(bg,2),(x,y))
def item(canvas,record,x0,x1,base,scale,cap=True):
    im=spr(record)
    l,u,r,b=im.getbbox()
    art=im.crop((l,u,r,b))
    art=nearest(art,scale)
    xc=(x0+x1)//2
    xx=xc-art.width//2
    yy=base-art.height
    canvas.alpha_composite(art,(xx,yy))
    d=ImageDraw.Draw(canvas)
    y=base+46
    spaced(d,xc,y,record['title'],F(27,'serif'),ivory,1,anchor='mm')
    if cap:
        text=f"{record['w']} × {record['h']}"
        x=xc
        d.text((x,base+82),text,font=F(19,'mono'),fill='#aeaabe',anchor='mm')
    return xx,yy,art.width
def footer(out,txt):
    d=ImageDraw.Draw(out)
    y=out.height-54
    d.line((58,y-34,out.width-58,y-34),fill='#403c54',width=2)
    d.text((60,y+1),txt,font=F(19),fill='#b8aec2',anchor='lm')
    for i,col in enumerate(['#cb414d','#ec764c','#ffcd63','#fbe5ae','#73bba8','#397e89','#304763','#3c395b']):
        x=out.width-58-34*(8-i)
        d.rectangle((x,y-9,x+27,y+10),fill=col)
def contact_chars():
    a=records()[:12]
    out=Image.new('RGBA',(1856,1208),ink)
    header(out,'暮潮王国·人物','12 位角色　/　待机、移动与职业动作','TIDEWATCH   /   CAST')
    stage(out,58,160,1798,626,610,1,41)
    stage(out,58,744,1798,1018,1008,1,28)
    # Monarchs are the focus. Every row is pixel aligned.
    top=[0,1,4,5,2]
    bottom=[3,6,7,8,9,10,11]
    def render(ids,scales,base,widths):
        start=58
        for i,k in enumerate(ids):
            end=start+widths[i]
            xx,y,w=item(out,a[k],start,end,base,scales[i])
            assert min(xx-start,end-xx-w)>=15
            start=end
    render(top,[5,5,4,4,4],610,[510,494,264,234,238])
    render(bottom,[3,3,3,3,3,3,3],1008,[201,240,182,196,226,408,287])
    footer(out,'标注尺寸为原始单帧画布（像素）。图中按整数倍展示，透明边距已省略。')
    out.convert('RGB').save(preview/'Characters.png',optimize=True)
def contact_buildings():
    a=records()[12:]
    out=Image.new('RGBA',(2240,2370),ink)
    header(out,'暮潮王国·建筑','12 座建筑　/　营地、防线、聚落与港口','TIDEWATCH   /   TOWN')
    groups=[([9,8,3,2],[800,534,319,471],[2,2,2,3],822,158),
            ([6,7,5,4],[540,494,538,552],[2,2,2,3],1456,944),
            ([0,1,10,11],[544,396,648,536],[3,3,2,2],2178,1572)]
    for row,(ids,width,scale,base,top) in enumerate(groups):
        stage(out,58,top,2182,base+10,base,2,687+row)
        start=58
        for i,k in enumerate(ids):
            end=start+width[i]
            xx,y,w=item(out,a[k],start,end,base,scale[i])
            assert min(xx-start,end-xx-w,y-top)>=18
            start=end
    footer(out,'标注尺寸为原始单帧画布（像素）。王城的四段闸门动作与灯塔、风车的循环均可在图鉴中播放。')
    out.convert('RGB').save(preview/'Buildings.png',optimize=True)
if __name__=='__main__':
    contact_chars()
    contact_buildings()
    for f in ('Characters','Buildings'):
        a=Image.open(preview/(f+'.png'))
        a.resize((a.width//2,a.height//2),Image.Resampling.LANCZOS).save(test/(f+'_small.png'))

