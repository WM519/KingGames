from catalog import *
rows="""Calendar_Trees 四季树 春 夏 秋 冬
Salt_Marsh 盐沼 白昼 暮色 夜晚 黎明
Salt_Path 盐岸路 白盐 潮池 晶体 栈桥 泥沼 河口
Season_Path 四季道路 春 夏 秋 冬
Halo 光晕 琥珀 霜白 绯红
Shadows 投影 步行 蹄下 建筑 木箱
Archipelago 群岛 高水城 松林 盐场 霜岛 深渊 灯岛
Corsair 海船 下水 航行 停泊
Quayside 码头 中段 系桩 货物 泊位 台阶 渔场
Sea_Chart 海图 航线
Shipwright 船坞 龙骨 肋骨 船板 索具
Skiff 小舟 漂流 划桨 撒网
Waymarks 海标 抵达 安全 风暴 灯塔 锁 船 礁石 路径 宝库
Bars 状态条 空 日 月 生命 体力 威胁 金币 残影
Buttons 按钮 常规 危险 按下 禁用 焦点
Coop_Sigils 双人徽章 日 月 日左 日右 月左 月右 日标 月标
Digits 数字符号 0 1 2 3 4 5 6 7 8 9 加 减 斜线 冒号 无限 乘
Gamepad 手柄 A B X Y 左 右 上 下 LB RB LT RT 菜单 视图 LS RS
Keyboard 键盘 A D W S 左 右 上 下 空格 Shift E Q Esc 回车 Tab 空白
Mouse 鼠标 左键 右键 中键 滚轮
Selections 选择框 发光 禁用
Toggles 开关 关 开 勾 空 单选 选中 声音 静音
Fox_King 灵狐国王 待机 步行 冲刺 嚎叫
Fox_Queen 灵狐女王 待机 步行 冲刺 嚎叫
Fox_Shrine 灵狐祠 沉睡 供奉 苏醒
Foxfire 狐火坐骑 待机 步行 冲刺 嚎叫
Keepsakes 信物 日 月 羽毛 珍珠 指南针 钥匙 铃 余烬
Night_Mare 夜马 待机 步行 疾驰
Waystone 界石 封印 点亮
White_Stag 白鹿 待机 步行 疾驰
Inlet 海湾 日 暮 夜
Lightning 闪电 叉闪
Mist 水雾 薄纱
Petals 飘落物 秋叶 花瓣 萤火
Rain 雨 阵雨
Ripples 涟漪 波圈 浪花
Snow 雪 降雪
Wind 风 阵风
Twin_HUD 双人布局 同屏 离屏
Menu_Frame 菜单底板 暂停 设置 读档
Night_Poster 横版海报 标题 无字
Square_Poster 方形海报 标题 无字
Book_Poster 竖版海报 标题 无字"""
d={}
for row in rows.splitlines():
 key,name,*tags=row.split();d[key]=(name,' '.join(tags),name+' · '+'、'.join(tags))
for a,b in zip('Camp Wood Stone Tower Bowyer Forge Lodge Mill Hall Keep Slip Cape'.split(),'营地 木墙 石墙 箭塔 弓坊 铁匠铺 小屋 磨坊 大厅 城堡 船台 海角'.split()):d['Snow_'+a]=(b+'积雪','薄雪 厚雪','与首批对应建筑画布对齐')
p=HERE/'extend.py'
if 'Night_Poster' not in p.read_text(encoding='utf8'):p.open('a',encoding='utf8').write('\nextra.update('+repr(d)+')\n')
p=HERE/'export.py'
s=p.read_text().replace("'Firmament','First_Watch'","'Firmament','First_Watch','Sea_Chart','Inlet','Night_Poster','Square_Poster','Book_Poster'").replace("if item['group'] not in ('Scenes','Coast') or item['id'] in ('Trees','Verge'):","if (item['group'] not in ('Scenes','Coast','Covers') or item['id'] in ('Trees','Verge')) and item['id'] not in 'Sea_Chart Inlet Mist Petals Quayside Rain Ripples Snow'.split():").replace('assert set(np.unique(a))<=set([0,255])',"if item['id'] not in 'Halo Shadows Wind Lightning'.split():assert set(np.unique(a))<=set([0,255]),item['id']")
p.write_text(s)