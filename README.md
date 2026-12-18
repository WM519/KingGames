# 暮潮王国 · 守潮之夜

**Windows 单人试玩 V0.1.1**　·　Godot 4.8　·　像素海岛经营与防守

骑马或乘白鹿巡守两岸，用金币招募弓手和工匠。黄昏前筑起木墙，夜里借潮钟之力击退来敌。守住第三夜，保住王冠与潮钟。

[下载 Windows 试玩包](https://github.com/WM519/KingGames/releases/download/v0.1.1/Tidewatch_0.1.1_Windows.zip)　·　[操作说明](Builds/Windows/开始游戏.txt)　·　[实机演示视频](https://github.com/WM519/KingGames/releases/download/v0.1.1/Tidewatch_0.1.1_Coins.mp4)　·　[版本记录](https://github.com/WM519/KingGames/releases)

完整解压 Windows 试玩包，保留同目录下的 `Tidewatch.pck`，双击 `Tidewatch.exe` 开始。支持 Windows x64，无需安装 Godot。

[阅读制作手册](Docs/index.html)　·　[中文文档目录](Docs/00_游戏总体策划.md)　·　[Godot 工程](Game/project.godot)　·　[含美术与音频的开发源包](https://github.com/WM519/KingGames/releases/download/v0.1.1/Tidewatch_0.1.1_Source.zip)　·　[美术清单](Docs/美术资源清单.csv)

![高水城](Docs/Preview/title.png)

进入开始游戏，选择卷宗和君主。按 A 向西找工匠，靠近后按 E 招募。两侧木墙与两名弓手准备妥当后，回到王城敲钟。夜间按空格释放潮音。游戏在新建王国和每个黎明自动存档。学习模块仅保留接口，单人游戏可离线完成。

## V0.1.1　疾驰和金币

- 按 **Q** 或手柄 **Y** 朝面前抛出一枚金币。可以边骑边抛。金币着地后会弹一下，留下来等你折返拾取。靠近螺盗时也可能被它捡走。
- 左上角钱袋逐枚收金，最多装 20 枚。数字显示可立即使用的金额。金币飞入途中仍可正常支付。
- 按 **Esc → 游戏设置 → 金币大小** 预览并调节 75% 至 250% 的金币，默认 150%。按“完成”保留设置。在“操作与改键”里可修改丢币键。
- 国王与女王各有 16 帧疾驰，镜头与坐骑在同一时刻采样，按显示像素对齐。已有卷宗仍按黎明恢复。

## 运行源码

可以直接解压上方开发源包。使用 Git 克隆时，请先安装 Git LFS，确保 Aseprite 源稿和音频下载完整。

```shell
git lfs install
git clone https://github.com/WM519/KingGames.git
cd KingGames
git lfs pull
```

用 Godot 4.8 导入 `Game/project.godot`，完成资源导入后按 F5。制作手册和美术图鉴可以在本地浏览器中打开。详见[开发环境](Docs/01_开发软件与环境.md)。

## 美术合集

[守潮之夜图鉴](FirstNight/index.html) · [31 项美术清单](FirstNight/README.md) · [首批图鉴](Tidewatch/index.html)

原有两批美术包共 139 份 Aseprite 源稿，2208 帧。另有 [3 份首版补绘](Workshop/runtime/p0/Aseprite)及 [3 份疾驰与钱袋源稿](Workshop/runtime/v011/Aseprite)，合计 145 份源稿与 2334 帧。图鉴对应原来的两批。

## 首批素材

[打开中文图鉴](Tidewatch/index.html)　·　[首批源稿](Tidewatch/Aseprite)　·　[文件清单与用法](Tidewatch/README.md)

![暮潮河岸](Tidewatch/Preview/Twilight_native.png)

## 用 Aseprite 打开

| 想查看的内容 | 文件 |
|---|---|
| 人物与城堡合景 | [暮潮河岸，29 层、16 帧](Tidewatch/Aseprite/Twilight.aseprite) |
| 骑马的国王 | [曙光国王，12 层、36 帧](Tidewatch/Aseprite/Characters/01_Dawn_King.aseprite) |
| 骑白鹿的女王 | [潮汐女王，12 层、36 帧](Tidewatch/Aseprite/Characters/02_Tide_Queen.aseprite) |
| 可升降闸门的城堡 | [双塔王城，11 层、32 帧](Tidewatch/Aseprite/Buildings/B10_Highwater_Keep.aseprite) |
| 12 位人物 | [人物源文件](Tidewatch/Aseprite/Characters)　·　[中文总览](Tidewatch/Preview/Characters.png) |
| 12 座建筑 | [建筑源文件](Tidewatch/Aseprite/Buildings)　·　[中文总览](Tidewatch/Preview/Buildings.png) |

首批素材在 `Tidewatch`，扩展素材在 `FirstNight`。直接打开 `.aseprite` 即可编辑。绘制与测试脚本保存在 [Workshop](Workshop/README.md)，不需要安装或运行脚本才能使用成品。
