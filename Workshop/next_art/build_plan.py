from data import *
import xlsxwriter, io
from collections import Counter
from xlsxwriter.utility import xl_col_to_name
from PIL import Image,ImageColor
dest=OUT/'Tidewatch_Art_Plan.xlsx'
w=xlsxwriter.Workbook(dest)
w.set_properties({'title':'暮潮王国 · 补绘与素材准备','subject':'首夜可玩样段的美术规划','author':'Codex','comments':'据 Tidewatch 素材包核对。新增项目为制作建议。'})
ink='#20213A';blue='#313451';teal='#167067';mint='#BCEDE0';gray='#45536A';cream='#FFF2D3';yellow='#FFCF81'
paper='#FFFFFF';pale='#F2F5F8'
def fmt(**x):return w.add_format(dict(font_name='Microsoft YaHei',font_size=10,align='left',valign='vcenter',font_color=ink,**{})|x)
title=fmt(font_size=18,bold=True,bg_color=ink,font_color=cream,indent=1)
note=fmt(font_size=10,bg_color=blue,font_color='#EFF1FB',indent=1,text_wrap=True)
hint=fmt(font_size=10,bg_color='#E2F3ED',font_color='#135F55',indent=1,text_wrap=True)
head=fmt(font_size=10,bg_color=teal,font_color='#FFFFFF',bold=True,align='center',text_wrap=True)
section=fmt(font_size=12,bold=True,font_color=yellow,bg_color=ink,indent=1)
def body(bg,fg=ink,center=False,bold=False,**opts):
    return fmt(bg_color=bg,align='center' if center else 'left',indent=0 if center else 1,text_wrap=True,bold=bold,font_color=fg,bottom=1,bottom_color='#DFE5EC',**opts)
cells=[body(x) for x in (paper,pale)]
strong=[body(x,ink,False,True) for x in (paper,pale)]
cent=[body(x,gray,True) for x in (paper,pale)]
mono=[body(x,ink,True,False,font_name='Consolas',font_size=11) for x in (paper,pale)]
light=[body(x,teal,True,True) for x in (paper,pale)]
link=fmt(font_color=teal,bold=True,underline=1,bg_color='#E2F3ED',align='center',text_wrap=True)
countStyle=body('#E8F4F0',teal,True,True,font_size=14)
pct=body('#E8F4F0',teal,True,True,font_size=13,num_format='0%')
state=body('#EAF3FF','#24568B',True)
stages={'A':('首夜','#FFE7C1','#854218'),'M':('扩展','#D7F1EA','#176054'),'C':('后期','#E7E2F5','#574A7F')}
marker={k:body(bg,fg,True,True) for k,(label,bg,fg) in stages.items()}
filled=fmt(font_color='#16674D',bg_color='#CDEBDC',bold=True)
inprogress=fmt(font_color='#774711',bg_color='#FFE8C7',bold=True)
flag=fmt(font_color='#665288',bg_color='#ECE3F4',bold=True)
waiting=fmt(font_color='#807A73',bg_color='#EDEDEC')
photo=fmt(bg_color='#3A3854',bottom=1,bottom_color='#5E5872')
names=['首夜路线','补绘清单','现有素材','动作接点','提前定稿']
sheets={name:w.add_worksheet(name) for name in names}
def merge(s,row,a,b,label,sty):
    if a==b:s.write(row,a,label,sty)
    else:s.merge_range(row,a,row,b,label,sty)
def rowwrite(s,row,vals,styles,ht):
    s.set_row(row,ht)
    for j,(txt,f) in enumerate(zip(vals,styles,strict=True)):s.write(row,j,txt,f)
def setup(s,widths,line,brief,note2,titles=None,freeze=2):
    n=len(widths)
    s.hide_gridlines(2);s.set_zoom(85);s.set_landscape();s.set_paper(9);s.fit_to_pages(1,0)
    s.set_margins(.27,.27,.43,.45);s.center_horizontally()
    s.set_footer('&L暮潮王国  /  制作计划&R&A    &P / &N')
    s.set_tab_color([teal,'#C86E40','#508D9B','#7B66A3','#59607C'][list(sheets.keys()).index(s.name)])
    for i,width in enumerate(widths):s.set_column_pixels(i,i,width)
    for i,txt,sty,ht in ((0,line,title,40),(1,brief,note,32),(2,note2,hint,34)):
        s.set_row(i,ht);merge(s,i,0,n-1,txt,sty)
    if titles:
        rowwrite(s,3,titles,[head]*n,32)
        s.freeze_panes(4,freeze);s.repeat_rows(0,3)
    else:s.freeze_panes(3,0)
def pic(s,pos,img,size,desc):
    buf=io.BytesIO()
    img.save(buf,format='PNG')
    c,r=pos
    s.insert_image(r,c,desc+'.png',{'image_data':buf,'x_scale':size,'y_scale':size,'object_position':1,'description':desc})
def thumbnail(s,row,width,height,k,n):
    im=frame(k,n)
    box=im.getbbox()
    im=im.crop(box)
    ratio=min((width-12)/im.width,(height-8)/im.height)
    if ratio>1:ratio=int(ratio)
    tw,th=round(im.width*ratio),round(im.height*ratio)
    im=im.resize((tw,th),Image.Resampling.NEAREST)
    surf=Image.new('RGBA',(width-2,height-2),'#3A3854')
    surf.alpha_composite(im,((width-tw)//2,(height-th)//2))
    pic(s,(0,row),surf,1,k+'_'+str(n))
s=sheets['补绘清单']
setup(s,[66,82,86,198,89,233,372,335,105,178],'02   /   补绘清单   ·   31 项候选任务',
    '先按「阶段」筛选首夜。现有素材列中的数字是素材编号，B 开头代表建筑，Twilight 是合成场景。任务编号与素材编号分开。',
    '蓝色格可下拉切换状态。选「已完成」后首页自动计数。按玩法取舍，未采用的项目可选择「暂缓」。',
    ['任务','阶段','环节','补绘项','方式','现有素材或参考','建议交付内容','怎么检查','状态','备注或负责人'],3)
for i,(code,phase,name,mode,used,make,criterion) in enumerate(tasks):
    z=i%2
    rowwrite(s,i+4,[code,stages[code[0]][0],phase,name,mode,used,make,criterion,'未开始',''],
        [mono[z],marker[code[0]],cent[z],strong[z],light[z],cells[z],cells[z],cells[z],state,cells[z]],66)
end=len(tasks)+3
s.autofilter(3,0,end,9)
s.data_validation(4,8,end,8,{'validate':'list','source':['未开始','制作中','待检查','已完成','暂缓'],'error_title':'请选择状态','error_message':'请使用下拉菜单内的状态。','ignore_blank':False})
for st,style in [('已完成',filled),('制作中',inprogress),('待检查',flag),('暂缓',waiting)]:
    s.conditional_format(4,8,end,8,{'type':'cell','criteria':'==','value':'"'+st+'"','format':style})
s.set_h_pagebreaks([14,24])
s.print_area(0,0,end,9)

s=sheets['首夜路线']
setup(s,[120,135,162,164,164,170,168,162],'01   /   暮潮王国   ·   下一批美术先画什么',
      '建议先验证一个白天和一个夜晚。白天投币、招人、修木墙，夜里弓手守墙，天亮能看清战果与损失。',
      '现有 12 位角色、12 座建筑、1 份合成场景。素材已画出的动作与下一步需要的交互图分开列出。以下范围可按玩法调整。')
s.set_row(3,10)
s.set_row(4,30)
merge(s,4,0,7,'先把一条路做完整',section)
route=[
('01  走一段路','A01–04','把河岸拆成可横向连接的路。先摆两位骑手、弓手和木墙试比例，再试同一地点的昼夜对比。'),
('02  第一次投币','A05–07','拆金币，做价格槽、钱袋、空工具架、弓和锤。旅人先直接切换职业，后面再补换装动作。'),
('03  造第一堵墙','A08–09','沿用现成木墙，补地桩、木架、破损与残骸。维修可以倒用施工状态，木屑也可供敌人攻墙时使用。'),
('04  守住第一晚','A10–14','让弓手的箭飞出去，让敌人能受击和退场。补来袭方向、损失反馈与天亮结果，第一轮只需一种敌人。')]
for i,(step,ids,bodytext) in enumerate(route,5):
    z=i%2;s.set_row(i,51)
    merge(s,i,0,1,step,strong[z]);s.write(i,2,ids,light[z]);merge(s,i,3,7,bodytext,cells[z])
s.set_row(9,12);s.set_row(10,30);merge(s,10,0,7,'制作进度   /   在「补绘清单」的状态列更新',section)
rowwrite(s,11,['建议阶段','候选任务','已完成','暂缓','待完成','完成率','先后关系',''],[head]*8,29)
merge(s,11,6,7,'安排顺序',head)
for i,stage in enumerate(stages,start=12):
    rc=i+1;count=sum(1 for item in tasks if item[0][0]==stage)
    label=stages[stage][0]
    s.set_row(i,34);s.write(i,0,label,marker[stage])
    b="'补绘清单'!$B$5:$B$"+str(end+1);status="'补绘清单'!$I$5:$I$"+str(end+1)
    s.write_formula(i,1,f'=COUNTIF({b},A{rc})',countStyle,count)
    for j,t in enumerate(('已完成','暂缓'),start=2):
        s.write_formula(i,j,f'=COUNTIFS({b},A{rc},{status},"{t}")',countStyle,0)
    s.write_formula(i,4,f'=B{rc}-C{rc}-D{rc}',countStyle,count)
    s.write_formula(i,5,f'=IFERROR(C{rc}/(B{rc}-D{rc}),0)',pct,0)
    merge(s,i,6,7,{'A':'以能完成一次守城为目标','M':'按生产、升级和协作需要增补','C':'机制和平台确定后再做'}[stage],cells[i%2])
s.set_row(15,31);merge(s,15,0,7,'完成率按未暂缓的任务数计算。任务规模有差异，此数值不代表已完成的工时。',hint)
s.set_row(16,12);s.set_row(17,30);merge(s,17,0,7,'常用工作表   /   点击表名跳转',section)
for i,(name,blurb) in enumerate([
('补绘清单','31 项候选任务，包含复用来源、交付内容和检查方法。首夜只筛选 A 开头的 14 项。'),
('现有素材','25 份分层文档的缩略图、尺寸、锚点和可拆出的内容。编号对应项目里的英文文件名。'),
('动作接点','11 个建议触发时刻。包含动画标签内帧号、Aseprite 绝对帧号和经过时间。'),
('提前定稿','哪些用像素画、哪些交给引擎，哪些接口应该在批量画图前确定。')],18):
    s.set_row(i,31)
    merge(s,i,0,1,'',link)
    s.write_url(i,0,"internal:'"+name+"'!A1",link,name+'  →')
    merge(s,i,2,7,blurb,cells[i%2])
s.set_row(22,32);merge(s,22,0,7,'若首版就有双人同屏，请提前安排 M12。若只做静态展示，可直接使用已有场景与人物，暂缓建造和战斗状态。',hint)
s.fit_to_pages(1,1);s.print_area(0,0,22,7)


s=sheets['现有素材']
setup(s,[118,100,156,213,124,128,76,77,225,358],
      '03   /   现有素材   ·   先拆层，再决定补画量',
      '所有缩略图取自项目的第 1 帧，按格子大小缩放。实际摆放请用原图和锚点。这里的「层」按 Aseprite 从底到顶计，包含默认隐藏的可选层。',
      '源文件统一在 Tidewatch / Aseprite 内。人物在 Characters，建筑在 Buildings，场景为 Twilight.aseprite。完整分层对照见 Tidewatch / Info / Layers.csv。',
      ['首帧','类型','素材','文件名（省略后缀）','单帧像素','锚点 X, Y','层数','帧数','已有动作','可拆或注意事项'],3)
reuse=[
'第 10、11、12 层为王冠、投币手臂和金币。投币用独立物件时先在导出副本隐藏后续金币。',
'第 5 层为鹿头与角，第 7 层为披风。王冠与金币分层，宽门洞沿用现有比例。',
'第 5 层合并了弓、箭和手。提取箭时补好被手遮住的杆身。',
'第 5 层大锤与第 6 层挥锤手臂分开。可复用锤子制作工具架上的货物。',
'第 3 层剑、第 6 层盾牌。现有举盾能表示防御，攻击动作留待补画。',
'第 4 层为长枪和旗。画布较宽，碰撞区域按身体和枪尖分别确定。',
'第 5 层镰刀和手臂在一起。收割可联动农庄的第 10 层麦穗。',
'第 2 层含行囊和部分手臂。移除包袱后检查肩带及握杆处的像素。',
'第 2 层含手和钱袋，第 5 层有账本。钱袋的界面图形建议另画简化版。',
'第 6 层灯和萤火可作亮度参考。单独移动灯时，第 5 层弯钩需要一起检查。',
'第 6 层为驮载货物，第 7 层缰绳。可改成空载、交货两种状态。',
'第 2 层螺壳和第 6 层铜钩可独立改动。优先补受击与退场。',
'第 2 层帐篷，第 5 层火焰与帐灯。若单独摆篝火，连同第 6 层灶石和锅架一起拆。',
'第 1 层尖桩，第 2 层斜撑，第 5 层火把。破损墙需要改轮廓，不能只调暗。',
'第 1 层墙面、第 2 层城垛适合拆出破损版。与木墙中心对齐。',
'第 4 层 Archer 默认隐藏。后架和护栏前后分开，驻军可替换为独立的 03 弓手。',
'第 2 层挂弓与柜台画在一起。补空架底图，把弓作为库存单独显示。',
'第 8 层 Smith 默认隐藏，含工匠与火星。第 5 层炉火可拆作光照参考。',
'第 10 层麦穗可作成熟作物。水轮、水流和水花已分开。',
'第 8 层为转动的风帆。四叶结构每转四分之一圈就能无缝重复。',
'第 4 层铜钟与第 5 层钟面分开，可用于天亮或敌袭时的提示。',
'已有闭闸、升闸、开门、落闸四段。第 5 层铁闸和第 6 层拱门分开。',
'第 7 层船体、第 4 层主帆、第 8 层前方脚手架。单船另补被遮挡部分。',
'第 4 层扫光透镜。启用和熄灭状态可复用同一灯塔。',
'第 11 层岸线，第 15 层影子，第 26 层暖光，第 28 层倒影。静态构图不能直接循环滚动。']
assert len(reuse)==len(assets)
for i,(info,dsc) in enumerate(zip(assets,reuse)):
    z=i%2;k=info['id'].split('_')[0];p=meta(k);y=4+i
    dims=p['dimensions'].replace('x',' × ')
    raw=', '.join(str(p['anchor'][f]) for f in ('x','y'))
    data=['',{'Characters':'人物','Buildings':'建筑','Scene':'场景'}[info['type']],info['role'],info['id'],dims,raw,len(p['layers']),p['frames'],'、'.join(a['title'] for a in p['tags_0_based']),dsc]
    rowwrite(s,y,data,[photo,cent[z],strong[z],cells[z],cent[z],cent[z],mono[z],mono[z],cells[z],cells[z]],63)
    thumbnail(s,y,118,84,k,1)
s.autofilter(3,0,28,9);s.print_area(0,0,28,9);s.set_h_pagebreaks([13,21])
s=sheets['动作接点']
setup(s,[145,142,108,108,114,126,126,168,380],'04   /   动作接点   ·   建议在哪一帧让物件出现或变化',
    '图像与时长取自现有 PNG 和 JSON。帧号从 1 起算，时间从对应标签开始累加，按 1 倍速计算。图集 JSON 的索引比源帧号小 1。',
    '表中接点供制作试用，未写入游戏。投币的离手交接与落地交接选其一。攻击特效只在判定接触时播放。',
    ['原图截帧','角色或建筑','标签','段内帧号','源帧号','开始时刻\n毫秒','帧长\n毫秒','建议接点','如何衔接'],2)
for i,(k,key,num,caption,advice) in enumerate(cues):
    z=i%2;absframe,ms,len1=moment(k,key,num);y=i+4
    rowwrite(s,y,['',lib[k]['role'],key,num,absframe,ms,len1,caption,advice],
             [photo,strong[z],mono[z],light[z],mono[z],light[z],mono[z],strong[z],cells[z]],72)
    thumbnail(s,y,145,96,k,absframe)
s.autofilter(3,0,14,8);s.fit_to_pages(1,1);s.print_area(0,0,14,8)
s=sheets['提前定稿']
setup(s,[86,175,347,326,356],'05   /   提前定稿   ·   批量绘制之前先锁定的细节',
    '新素材的像素尺寸是第一轮试画建议。单体沿用现有画布，先用真实镜头测试一次，再决定是否扩大规格。',
    '可先做一张比例图、一张深夜测试图、一个木墙状态组。只要三张样图能说明玩法，再扩展同类素材。',
    ['顺序','先定什么','美术负责','程序或关卡负责','怎样减少返工'],2)
specs=[
('游戏镜头和比例','保持两位君主 112 × 88，弓手 72 × 64，木墙 112 × 88。用真实单体排版。','选逻辑分辨率与可视宽度，让玩家提前看到目标。','现有 1024 × 512 是合成场景尺寸，游戏镜头可以单独定。按常用窗口和两倍像素检视。'),
('脚下定位和朝向','现有单体锚点为宽度一半、高度减 4 像素，角色默认朝右。','镜像时连同手、箭口和工具挂点一起翻转，脚下锚点保持不变。','画布有透明留白。人物碰撞区域按身体设置，避开披风、长枪和鹿角。'),
('地图模块','先试宽 128 像素的直路与过渡块。山、树、岸、草丛分层，左右边缘留出可拼接空间。','地平线固定。远景比地面慢，太阳和地标独立放置。','先横向并排 3 段，再左右滚动。远山和岸线如果出现规律断口，先改接口。'),
('昼夜与光源','沿用 Tidewatch.gpl。控制深夜的最低亮度，炉火、灯芯、敌眼单独可选。','调色与昼夜过渡可共用一套色调参数，局部发光单独叠加。','先试同一条路的白天、黄昏、深夜，避免给每座建筑重画整套夜景。'),
('角色与工具分层','把可拿起的金币、王冠、弓、锤和箭分开。被手或架子遮住的部分补全。','定义手部、发射点和地面落点。一次交接只生成一个道具。','轨迹可交给引擎，原动画中已绘制的金币和飞箭要在交接帧隐藏或切换。'),
('建筑状态','标记、施工、完好、破损、残骸统一地面线。火把、旗、前栏杆和驻军拆层。','施工进度选择画面，修复可重用施工状态。倒塌时切换通行判定。','先做木墙整套。完工图沿用 B02，半毁时保留能辨认的轮廓。'),
('共用特效','试做 16 × 16 金币、32 × 8 飞箭、32 × 32 尘土或亮点。火星和碎片各画几种轮廓。','移动、抛物线、发射角度、闪白、击退和粒子数量可由程序控制。','先用同一套特效试不同场合。受击和退场要能立即区分。'),
('界面与双人','分开画价格槽、物品图标、焦点框和可伸缩底板。双人模式用日纹、月纹加颜色。','价格、日期、提示文案和按键根据规则与输入设备生成。','用两个价格与两种文本长度试排。不要将文字和数量直接画进按钮。'),
('导出与复核','母版保留分层和标签，导出透明 PNG 与 JSON。用原图大小检查清楚度。','切分按 JSON 的 frame 读矩形，按 duration 读毫秒。最近邻采样，优先整数缩放。','现有两位君主每行 12 格，其余单体每行 8 格。动作可能跨行，不依赖固定列号猜帧。'),
('后续内容边界','雨雪、额外岛屿、首领、船只和特殊坐骑先做剪影或小草图。','确认移动路线、交互距离、敌人能力和胜负规则后再定资产数量。','让现成 12 位角色与 12 座建筑先用起来，未确定的分支暂缓。')]
for i,(topic,draw,game,check) in enumerate(specs):
    z=i%2;rowwrite(s,4+i,[i+1,topic,draw,game,check],[light[z],strong[z],cells[z],cells[z],cells[z]],71)
s.fit_to_pages(1,1);s.print_area(0,0,13,4)
sheets['首夜路线'].activate()
w.close()
print(dest,dest.stat().st_size)

