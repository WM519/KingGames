from pathlib import Path
import json
from PIL import Image
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
ART=ROOT/'FirstNight'
OLD=ROOT/'Tidewatch'
TMP=HERE/'tmp'
AEXE=Path('D:/aseprite/Aseprite.v1.3.rc4/aseprite.exe')
categories={'Scenes':'合景','Coast':'河岸','Props':'物品','Defense':'防线','Units':'角色','FX':'特效','HUD':'提示'}
names={
'First_Watch':('四时段合景','白昼 黄昏 深夜 黎明','四个时段使用同一地面线，可按图层移动角色。第 22 层为绘制时生成的静态倒影。'),
'Causeway':('潮岸道路','沙路 石板路 碎石路 草岸一 草岸二 旧码头','六种路面横向互接。行走基线为图内第 13 像素坐标，底部 19 像素为护岸。'),
'Firmament':('天光与星野','白昼 黄昏 深夜 黎明','铺在画面最底层。第 2、3 层为星光和极光，可隐藏或调节透明度。'),
'Celestial':('天体与光晕','日轮 落日 潮月 朝阳','只放一份。为了改变时间与高度，可在场景内单独移动，不跟随云层重复。'),
'Cloudbank':('海风云带','白昼 黄昏 深夜 黎明','横向无缝循环。建议比远山更慢，并给风一个小的独立速度。'),
'Pinnacles':('雪峰远山','白昼 黄昏 深夜 黎明','左右相接的两道山脊，亮面、雪顶和远景分层。'),
'Firwood':('松林与村落','白昼 黄昏 深夜 黎明','中景层。山脊、屋顶、松树和薄雾可各自调整。'),
'Orchard':('近岸林丛','白昼 黄昏 深夜 黎明','靠近地面的林木。远近层请共用同一时段。'),
'Trees':('单株树木','桤木 青松 双松 花楸 枯木 垂柳','按地面锚点摆放。树根和草丛有独立图层。'),
'Verge':('路边小景','雏菊 金盏花 石楠 矮石 冬青 青灌木 蘑菇 长芦苇 莎草 蕨叶 缆桩 树桩','独立摆放或翻转。能够拆开花草、根茎和地面。'),
'Gold':('潮纹金币','旋转 地面闪光 投币小版','前两段用于拾取。Mint 段是从原君主的投币图层拆出并重新居中的小金币。'),
'Tools':('职业装备','大锤 弓箭 长镰 阔剑 纹章盾 旗枪 斧子 风灯','单格为透明物品图。领取装备后可切换到相应职业。'),
'Treasures':('战利品','金币堆 月光石 红榴石 日印','可用于地面掉落或任务标记，亮点和底座均可编辑。'),
'Tool_Rack':('装备架','满架 只有弓 只有锤 空架','四种库存共用一副木架。两种工具分别成层。'),
'Crowns':('落地王冠','日冠 月冠','从两位君主的冠冕图层提取，补了落地反光和闪烁。与失冠动作配合使用。'),
'Palisade':('木墙五状态','选址 施工 完工 破损 倒塌','与原 B02 木墙同尺寸、同锚点。维修复用施工状态。'),
'Moonwell':('潮涡石门','沉寂 来袭','石拱、潮涡、符文和水花各自分层。敌人从入口前方出现。'),
'Tidebell':('守潮钟','未激活 待命 敲响','可作开始战斗或发布警报的交互点，敲响时显示声波。'),
'Breakwater':('岸防烽火','点燃 熄灭','石台、火焰和金属火盆分层，熄火可用于失守提示。'),
'King_Reaction':('曙光国王 · 扩展','受击 失冠 无冠待机 无冠行走 无冠疾驰 交接投币','沿用 112 × 88 画布。Offer 第 7 帧起交给独立金币。使用 Stripped 前先生成独立王冠。'),
'Queen_Reaction':('潮汐女王 · 扩展','受击 失冠 无冠待机 无冠行走 无冠疾驰 交接投币','无冠状态补画发顶。与第一版骑乘动画共用锚点，女王向左时同时翻转释放点。'),
'Hook_Reaction':('潮壳钩兵 · 扩展','受击 缩壳退场','只在被击中时播放 Hurt。Withdraw 结束后移除实体并结算一次掉落。'),
'Arrow':('飞行箭矢','铁箭 霜箭 火箭 折箭','飞箭向右，定位点在箭尖附近。与原弓手 Shoot 第 7 帧对接。'),
'Burst':('闪光','命中 拾取 招募 护盾','中心对齐。按事件播放一次，可独立隐藏内核或粒子。'),
'Debris':('破碎飞屑','断木 碎石 碎壳','以触击位置作为锚点。落下的碎片留有重力轨迹。'),
'Footfall':('蹄下特效','踏尘 溅水','贴地生成。疾驰或湿地可直接翻转播放。'),
'Purse':('钱袋容量','空袋 少量 半满 鼓胀 满袋','五种库存形态。数字由界面排版，不会烘焙进源图。'),
'Cost':('支付槽','未付 已付 不足 下一格 锁定 退还','按价格重复排列。用铜圈、金币和红叉区分状态。'),
'Alarm':('来袭方向','来自左侧 来自右侧','分左右两段。提示敌人的进入方向。'),
'Signals':('操作徽记','招募 建造 维修 战斗 防守 拾取 向左 向右 继续 重试 瞄准 休息','可用于交互提示、触控键与短时反馈。'),
'Panel':('对话底板','青潮 绯红 靛蓝','按九宫格拉伸。建议四边各留 12 像素，角饰不缩放。'),
'Night_Title':('守潮之夜题字','掠光','为首夜小样逐笔绘制，墨边、刻面与掠光分层，可隐藏闪光使用静态版。'),
'Outcome':('结算徽章','守住 失守','用日出和破冠表示结果。文字和按钮不写入图内。')
}
from extend import extra_groups,extra
categories.update(extra_groups)
names.update(extra)
def specs():
    items=[]
    for ident,(name,labels,desc) in names.items():
        paths=list((ART/'Aseprite').glob('*/'+ident+'.aseprite'))
        assert len(paths)==1,ident
        file=paths[0]
        group=file.parent.name
        lines=(TMP/(ident+'.csv')).read_text().splitlines()
        w,h,c,n,x,y,l=map(int,lines[0].split())
        start=0;tags=[]
        for row,cn in zip(lines[1:],labels.split(),strict=True):
            key,num=row.split()
            tags.append(dict(key=key,cn=cn,start=start,count=int(num)))
            start+=int(num)
        assert start==n
        items.append(dict(id=ident,name=name,group=group,desc=desc,tags=tags,w=w,h=h,n=n,cols=c,layers=l,pivot=[x,y],ase=file.relative_to(ART).as_posix(),png=f'PNG/{group}/{ident}.png',sheet=f'Sheets/{group}/{ident}.png',json=f'Sheets/{group}/{ident}.json'))
    return items
def inventory():return json.loads((ART/'Info'/'assets.json').read_text(encoding='utf8'))['items']
def olditems():
    return json.loads((OLD/'Info/manifest.json').read_text(encoding='utf8'))['assets']

