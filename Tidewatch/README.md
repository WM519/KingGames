# 暮潮王国 · 像素人物与建筑

这套原创侧视像素素材以海边小王国为背景。12 位角色与 12 座建筑共 448 帧，另附 16 帧的分层场景《暮潮河岸》。

![暮潮河岸](Preview/Twilight_native.png)

## 先看，再改

- **浏览动作**　解压整个文件夹，双击 [index.html](index.html)。选人物或建筑，点动作标签，点任意帧可暂停。左右方向键逐帧切换。网格、浅色底和深色底适合检查边缘。
- **编辑像素**　用 Aseprite 打开下表的源文件。画面底部的时间轴按动作分段。点图层旁的小眼睛能单独开关服装、工具、旗帜等部件。时间轴中的联动帧共享图像，若只改其中一帧，先取消该帧的链接。
- **查看整景**　[分层场景](Aseprite/Twilight.aseprite) 有 29 层，按默认快捷键 Enter 可播放 2.4 秒循环。[循环 GIF](Preview/Twilight.gif) 用于快速查看，[双倍静帧](Preview/Twilight.png) 保留完整色彩。
- **查图层和动作**　[中文图层对照](Info/Layers.csv) 和 [动作帧表](Info/Animations.csv) 可用表格软件打开。素材名使用英文，表格按中文名、文件名和时间轴位置对应。
- **直接取图**　[PNG](PNG) 为各素材透明首帧，[Sheets](Sheets) 为图集和同名 JSON。图鉴里的“单帧 PNG”和“动作条 PNG”导出当前朝向的原始像素，不包含预览背景、定位点或缩放。源文件、图集和 JSON 始终保留原朝向。

## 人物

[人物总览大图](Preview/Characters.png)　·　人物默认面向右。两位君主的坐骑、披风、骑手、王冠与金币均可分别编辑。

| 人物与源文件 | 单帧像素 | 图层 | 总帧数 | 动作 |
|---|---:|---:|---:|---|
| [曙光国王](Aseprite/Characters/01_Dawn_King.aseprite) | 112 × 88 | 12 | 36 | 待机、行走、疾驰、投币 |
| [潮汐女王](Aseprite/Characters/02_Tide_Queen.aseprite) | 112 × 88 | 12 | 36 | 待机、行走、疾驰、投币 |
| [林地弓手](Aseprite/Characters/03_Archer.aseprite) | 72 × 64 | 6 | 24 | 待机、行走、射箭 |
| [赤巾工匠](Aseprite/Characters/04_Builder.aseprite) | 80 × 64 | 6 | 24 | 待机、行走、挥锤 |
| [日徽骑士](Aseprite/Characters/05_Knight.aseprite) | 96 × 72 | 6 | 24 | 待机、行走、举盾 |
| [青旗枪兵](Aseprite/Characters/06_Pikeman.aseprite) | 144 × 88 | 5 | 24 | 待机、行走、突刺 |
| [麦田农夫](Aseprite/Characters/07_Farmer.aseprite) | 96 × 64 | 5 | 24 | 待机、行走、收割 |
| [行囊旅人](Aseprite/Characters/08_Wayfarer.aseprite) | 64 × 64 | 5 | 24 | 待机、行走、伸手 |
| [王室司库](Aseprite/Characters/09_Treasurer.aseprite) | 64 × 64 | 5 | 24 | 待机、行走、抛币 |
| [提灯守夜人](Aseprite/Characters/10_Lantern_Keeper.aseprite) | 88 × 72 | 7 | 24 | 待机、行走、举灯 |
| [驮驴行商](Aseprite/Characters/11_Caravan.aseprite) | 128 × 64 | 9 | 24 | 待机、行走、招手 |
| [潮壳钩兵](Aseprite/Characters/12_Reef_Hook.aseprite) | 88 × 60 | 6 | 24 | 待机、疾行、挥钩 |

## 建筑

[建筑总览大图](Preview/Buildings.png)　·　箭塔和铁匠铺各有一个可选人物层，初始状态不显示。

| 建筑与源文件 | 单帧像素 | 图层 | 总帧数 | 动作 |
|---|---:|---:|---:|---|
| [旅人营地](Aseprite/Buildings/B01_Camp.aseprite) | 176 × 112 | 6 | 8 | 循环 |
| [尖木栅墙](Aseprite/Buildings/B02_Palisade.aseprite) | 112 × 88 | 5 | 8 | 循环 |
| [石砌城墙](Aseprite/Buildings/B03_Rampart.aseprite) | 128 × 112 | 5 | 8 | 循环 |
| [林哨箭塔](Aseprite/Buildings/B04_Watchtower.aseprite) | 144 × 224 | 11 | 8 | 循环 |
| [弓箭铺](Aseprite/Buildings/B05_Bowyer.aseprite) | 168 × 128 | 8 | 8 | 循环 |
| [铁匠铺](Aseprite/Buildings/B06_Smithy.aseprite) | 208 × 168 | 8 | 8 | 循环 |
| [水车农庄](Aseprite/Buildings/B07_Watermill_Farm.aseprite) | 256 × 184 | 12 | 8 | 循环 |
| [风车磨坊](Aseprite/Buildings/B08_Windmill.aseprite) | 216 × 240 | 9 | 16 | 转动 |
| [钟楼议事厅](Aseprite/Buildings/B09_Guildhall.aseprite) | 256 × 240 | 9 | 8 | 循环 |
| [双塔王城](Aseprite/Buildings/B10_Highwater_Keep.aseprite) | 384 × 320 | 11 | 32 | 闭闸、升闸、开门、落闸 |
| [潮港船坞](Aseprite/Buildings/B11_Shipyard.aseprite) | 288 × 208 | 9 | 8 | 循环 |
| [海岬灯塔](Aseprite/Buildings/B12_Lighthouse.aseprite) | 184 × 288 | 8 | 16 | 扫光 |

## 常用操作

**让箭塔驻军或让工匠打铁**　打开林哨箭塔文件里的 `Archer • optional` 图层，或铁匠铺里的 `Smith • optional` 图层，再播放时间轴。默认 PNG、图集和图鉴展示空建筑。要使用带人的版本，可在开启该层后从 Aseprite 重新导出。

**让王城开门**　Aseprite 里第 1–8 帧为闭闸 `Closed`，第 9–16 帧升闸 `Raise`，第 17–24 帧为开门 `Open`，第 25–32 帧落闸 `Lower`。如需持续开放，循环播放 `Open`。拱门内为透明区域。两位君主分别居中时，完整动作都能放进门洞。

**改场景构图**　场景内的角色和建筑各为独立合成图层，细改零部件请打开对应的单体源文件。场景第 15 层是投影，第 26 层是暖光，第 28 层是水面倒影。移动物件后需同步调整这些已绘制的图层。场景与离线图鉴不会自动跟随另存后的单体文件更新。

## 使用规格

- 角色和建筑的坐标原点在左上角，定位点是 `(画布宽 ÷ 2, 画布高 − 4)`。例如两位君主是 `(56, 84)`，双塔王城是 `(192, 316)`。图鉴的准星按钮可显示定位点和地面线。
- 两张君主图集每行 12 格，其余每行 8 格。从左到右、从上到下读取。图格无裁边、旋转、间距或空帧。单个动作可能跨行，以 JSON 的 `frames[].frame` 和 `meta.frameTags` 为准。
- JSON 的起止帧从 0 计数且都包含在内。中文帧表按 Aseprite 界面从 1 计数。帧时长见 `duration`，单位为毫秒。投币、挥锤等有快慢变化的动作保留了单帧时长。
- 透明单体采用 RGBA 像素，边缘透明度仅为 0 或 255。保留原生尺寸，放大用最近邻和整数倍。用于 2D 项目时可关闭有损压缩与多级渐远纹理，避免邻帧颜色渗入。
- [共享调色板](Info/Tidewatch.gpl) 包含 16 组明度色阶，每组 8 色，另有一个全局透明位。场景使用额外的天空渐变、水面和灯光颜色。调色板已嵌入全部源文件。
- [来源与检查](Info/Provenance.md)　·　[素材清单](Info/manifest.json)　·　[图像检查报告](Info/raster-report.json)
