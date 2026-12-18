# 暮潮王国 · 守潮之夜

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
| A01 | 比例与摆放样张 | First_Watch |
| A02 | 昼夜配色样张 | Firmament Celestial First_Watch |
| A03 | 横向道路和岸边 | Causeway Verge |
| A04 | 可滚动远山和树林 | Cloudbank Pinnacles Firwood Orchard Trees |
| A05 | 独立金币与落地闪光 | Gold Burst |
| A06 | 钱袋和价格提示 | Purse Cost |
| A07 | 招募反馈和工具领取 | Settler Tools Tool_Rack King_Reaction Queen_Reaction |
| A08 | 木墙选址与施工 | Palisade Debris |
| A09 | 木墙损坏与维修 | Palisade |
| A10 | 独立飞箭与命中 | Arrow Burst |
| A11 | 敌兵受击、退场和掉落 | Hook_Reaction Gold |
| A12 | 君主受击和失冠 | King_Reaction Queen_Reaction Crowns |
| A13 | 入夜警告和敌袭方向 | Alarm Signals |
| A14 | 守住与失守提示 | Outcome Night_Title |
| M01 | 石墙升级和残骸 | Rampart |
| M02 | 箭塔驻军与射击 | Tower_Split Tower_Garrison |
| M03 | 农田生长与收入 | Wheat Supplies |
| M04 | 可砍树与资源点 | Pine_Felling Alder_Felling |
| M05 | 未分工村民与逃跑 | Settler |
| M06 | 停步、疲劳与恢复 | Mare_Rest Stag_Rest |
| M07 | 第二种敌兵和携物撤离 | Glimmer_Thief Shell_Warden |
| M08 | 骑士攻击与守军受击 | Knight_Arms Archer_Fallback Pike_Fallback |
| M09 | 狩猎与买卖 | Merchant_Delivery Hare Copper_Hart Bristleback Forage |
| M10 | 动态水面、脚尘与提灯光 | Inlet Ripples Footfall Halo Shadows |
| M11 | 暂停、设置和操作提示 | Menu_Frame Panel Buttons Keyboard Gamepad Mouse Toggles |
| M12 | 双人辨识与离屏提示 | Twin_HUD Coop_Sigils Purse |
| C01 | 造船、离港和岛屿图 | Shipwright Corsair Quayside Skiff Archipelago Sea_Chart Waymarks |
| C02 | 第二种地貌和天气 | Salt_Marsh Salt_Path Calendar_Trees Season_Path Rain Snow Mist Lightning Petals Wind |
| C03 | 特殊夜袭与首领 | Moonray Bastion_Crab Abyss_Regent |
| C04 | 特色坐骑和遗迹 | Foxfire Fox_King Fox_Queen White_Stag Night_Mare Fox_Shrine Waystone Keepsakes |
| C05 | 主菜单、存档与宣传图 | Menu_Frame Night_Poster Square_Poster Book_Poster |
