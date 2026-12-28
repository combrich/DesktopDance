# 小怪兽舞旧精灵条（已停用，不再打包）

> **现状（2026-12-27）**：小怪兽舞已改为「多个桌面图标拼成一只大怪兽」的编舞：前 28 拍参考舞蹈视频，后 28 拍参考 `motion/basketball-motion.json` 的篮球动作，共 56 拍一循环。每个图标只做位置、旋转、缩放，不再播放角色精灵条，也不会出现单只小怪兽的半透明重影。
>
> 本目录的 `strips/`、`manifest.json` 和 `monster-dance-v1.zip` 是**旧方案**的预渲染素材，仅为历史记录保留；Windows EXE 已不再内嵌 `monster-dance-v1.zip`（`windows/DesktopDance.csproj` 已移除该资源），`build.sh` 也不再复制到 App 中。`tools/generate_monster_dance_sprites.py` 同样只用于复现旧素材，不是当前小怪兽舞的构建步骤。当前动作代码在 `windows/src/Choreo.cs` 的 `MonsterVideoSkeleton` / `MonsterBasketballSkeleton` / `MonsterDance`。

## 旧方案规格（仅作记录）

- 旧方案每只小怪兽跳自己的动作：一条精灵条只属于一个角色，做抬臂、推掌、摆拳、踏步等轮廓变化。
- 29 个内置角色全部覆盖，名单与 `IconPackStore.Roles`（Windows）/ `MonsterDanceClip.roles`（Mac）一致。

## 规格

- 每拍 **2 帧** × **两轮各 28 拍** = **112 帧**一循环（播放时相邻帧线性淡入，动作更顺滑）。
- 单帧 **128×128** RGBA（预乘 alpha 下采样，透明边缘无黑边）。
- 每个角色一条横向精灵条：**14336×128** PNG，存放在 `strips/<角色>.png`。前 56 帧是视频舞，后 56 帧是篮球舞。
- `monster-dance-v1.zip`：包含 `manifest.json` 和 29 张 `strips/<角色>.png`；旧 Windows 版曾把它作为内嵌资源打进 EXE，Mac 旧打包脚本曾复制 `strips/` 到 `Contents/Resources/monster-dance/strips`。
- `manifest.json`：记录 `version=2`、`frames=112`、`rounds=2`、`roundBeats=28`、`loopBeats=56`、`subframesPerBeat=2`、`frameSize=128`、29 个 `roles` 和对应的 `strips/<角色>.png` 路径。

## 旧素材来源与生成方式

原图来自仓库已有的内置图标包 [`assets/icon-packs/romancheng-ui-v2/PNG`](../icon-packs/romancheng-ui-v2/PNG)（29 个 512×512 RGBA 角色，包内文件未修改）。原始图标包本身只有单张立绘，没有独立的手/腿图层，所以生成器对整张角色做**连续位移场 `cv2.remap`**：

- 左右外侧肢体区域绕肩部方向抬升、外推，低位区域做交替摆拳，脚部做小幅踏步；
- 脸部和躯干中心基本保持不动；位移是连续映射，不剪切块、不复制肢体，因此不会出现撕裂边缘或断肢；
- 位移幅度有上限，并对过宽的非人形角色（如罗曼城本体、趴趴素龙）减小幅度。

第一轮 28 拍动作分段（与参考视频节奏对应）：

| 拍段 | 动作 |
| --- | --- |
| 0–1 | 一手扶脸/墨镜，另一手垂在腰侧 |
| 2–3 | 放手，单臂向外抬/举拳 |
| 4–7 | 双手交替上举 |
| 8–9 | 双掌向外推 |
| 10–13 | 双手收回胸前/腰前，身体左右扭转 |
| 14–17 | 画面左侧手臂持续抬高，另一手在腰侧/胸前低位摆动 |
| 18–22 | 低位屈肘，双拳交替摆动 |
| 23–27 | 双臂向两侧展开，再收回 |

其中 `ARM_L` / `FIST_L` / `STEP_L` 作用于画面左侧（`warp_frame` 中 `side = -1`），`ARM_R` / `FIST_R` / `STEP_R` 作用于画面右侧（`side = +1`）。

第二轮 28 拍篮球主题动作分段（从打篮球动作数据的重心、手腕、脚踝、倾斜和球轨迹每拍抽样后映射到同一套位移场）：

| 拍段 | 动作 |
| --- | --- |
| 0–3 | 低位侧向运球、拍球手臂摆动与身体起伏 |
| 4–7 | 换手运球、高位交叉运球 |
| 8–11 | 停顿、背后/来回运球与快速重心切换 |
| 12–15 | 收球，把球举到肩部 |
| 16–18 | 过头传球/投篮出手，双臂上伸 |
| 19–21 | 低位接球，沉到防守半蹲 |
| 22–24 | 宽站姿防守滑步，双臂展开、双脚交替挪步 |
| 25–27 | 收势踏步，回到下一轮视频舞 |

## 重新生成

需要 Python 3、OpenCV（`cv2`）、NumPy、Pillow：

```bash
python tools/generate_monster_dance_sprites.py
# 顺便导出一张关键拍预览图：
python tools/generate_monster_dance_sprites.py --preview D:/tmp/monster-dance-preview.png
```

旧生成器会从 `motion/basketball-motion.json` 读取篮球动作并生成第二轮 28 拍动作表；校验每张表长度都是 28、尺寸正确，并校验每帧 alpha 覆盖率不低于原图的 86%，然后覆盖写入 `strips/`、`manifest.json` 和 `monster-dance-v1.zip`。当前版本不需要运行它，也不要把它重新加回 EXE 内嵌资源。
