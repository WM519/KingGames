# 暮潮王国 · 绘图工作区

成品在上级目录的 [Tidewatch](../Tidewatch/README.md)。这个目录保存 Lua 画笔、人物和建筑的像素坐标、场景合成脚本与校验工具。测试图和中间导出保存在 `test`，未放进交付 ZIP。

## 绘图源代码

| 文件 | 内容 |
|---|---|
| [core.lua](core.lua) | 整数像素画笔、128 色调色板、图层创建、帧时长、动画标签和切片锚点 |
| [mounts.lua](mounts.lua) | 两位君主的服饰、坐骑与投币动作 |
| [people.lua](people.lua) | 其余 10 位角色和职业动作 |
| [structures.lua](structures.lua) | 木构、石砖、屋顶、旗帜、水轮等建筑画笔 |
| [town.lua](town.lua) | 营地、防线、弓铺、铁匠铺和水车农庄 |
| [landmarks.lua](landmarks.lua) | 风车、钟楼、双塔王城、船坞、灯塔 |
| [scene.lua](scene.lua) | 河岸背景、角色摆放、光照和波纹倒影 |
| [gallery.html](gallery.html) | 中文图鉴模板，图片与数据由 make_gallery.py 嵌入 |

## 制作顺序

所有相对路径均从工作区根目录解析。Lua 入口使用 Aseprite 1.3 的批处理模式。测试时使用本机 Aseprite 1.3-rc4-dev、Python 3.14、Pillow 12、NumPy 2.3 与 Godot 4.8。

1. `main.lua` 先画角色再画建筑。它会按原名重新生成源文件和静态 PNG，若已手工改图，建议在工作区副本里运行。横向中间帧条写入 `Workshop/test`，供场景和校验读取。
2. `roundtrip.py` 从 Aseprite 重新打开每个单体并生成多行图集和 JSON，核对所有帧。`gate.py` 检查开门时的角色遮挡。
3. `bake.lua` 组合 16 帧场景，`export_scene.py` 复核场景并制作 GIF。`backdrop.lua` 提取图鉴的河岸背景。
4. `catalog.py` 制作图录，`inspect.lua` 读取所有文档图层，`qa_art.py` 使用 create-game-assets 中的图像检查工具。`engine_check` 仅用于在 Godot 中无窗口读取各张图集。
5. `make_gallery.py` 生成离线图鉴。`finish.py` 写入图层、动作表和素材清单，核对图鉴数据。`docs.py` 写入中文说明，`package.py` 打包并从解压副本再次检查。

运行脚本会重新生成对应输出。若只调整某一个角色，直接用 Aseprite 打开 [单体源文件](../Tidewatch/Aseprite/Characters) 并另存即可。

## V0.1.2 双岸航灯

从工作区根目录运行 `python Workshop/runtime/coast.py` 可以在 Aseprite 中重建八份海岸与海图源稿。绘图逻辑在 [coast.lua](runtime/coast.lua)，已交付的[分层源稿](runtime/v012/Aseprite)可以直接打开。重建会覆盖同名文件，修改过的画稿请先另存。

将运行图集同步到 Godot 使用 `python Workshop/runtime/atlas.py`。使用 `python Workshop/runtime/inventory.py` 核对源稿与图集，使用 `python Workshop/runtime/handbook.py` 更新中文手册。[Windows 构建步骤](../Docs/01_开发软件与环境.md)包含临时目录、启动、存档、三夜验证和本机安装。
