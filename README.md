# 《潮汐孤岛 · 渔港物语 · Castaway Tide》

> **Godot 4.8-stable** · 手绘水彩 2.5D 治愈系赶海出海与渔港经营游戏（`gl_compatibility` / WebAssembly HTML5）

- **在线试玩（GitHub Pages）**：https://htobty.github.io/castaway-tide/
- **发行下载（Releases）**：https://github.com/htobty/castaway-tide/releases/tag/v2.0.0-web

---

## 一、核心玩法与内容体量（v2.0.0-web）

- **全量重绘角色与生态多帧动画**：主角新增**4 帧侧向行走 + 独立冲刺跑步姿 + 背面行走 (`W`) + 砍伐/赶海动作帧**与转身挤压/工具水彩挥砍弧光；橘猫「阿橘」新增**四足侧向行走 4 帧与蜷缩睡姿**（告别平移坐姿）；海蟹新增**2 帧横爬 + 金色招财蟹**，海鸥实现**真上举/下扑双帧扇翅**；所有收获弹出**抛物线弹跳 + 磁吸飞入背包**光球。
- **全场景实体碰撞与智能猫伴 AI**：树木、礁石、木箱、建筑、灯塔、图腾、沉船、船员、商船船体及橘猫全面接入**实体碰撞与圆形切线滑行**（含防卡死向外脱困机制）；橘猫拥有**个人空间避让 + 主动嗅探沙下宝藏 + 跟随 + 营地漫步/打盹**状态机，彻底消除角色与宠物重叠。
- **赶海深度与惊喜事件**：新增**沙滩动态喷水眼**（挖掘竹蛏/珍珠生蚝）、**主动逃逸海蟹追逐与金色招财蟹**（掉肥青蟹 `×2 + 18金`）、**阿橘寻宝**、以及**海产单尾重量纪录与完美星级奖金**（图鉴卡片展示 `纪录 XX.X kg`）。
- **实时半日潮汐、港口悬赏与海鲜交易**：退潮露出 16 处赶海潮池，乘筏/渔船在 10 处深海渔场撒网捕鱼；赶海与深海撒网内置**精准节奏抓捕条与连击奖励**，东南港「海鸥号」商船提供**每日 3 单港口悬赏委托**（全完成奖 **`+50 金`**）；支持 **48 种物品**、**20 条配方**与每日热销 `1.5×` 报价。
- **生态写实采集与多阶段再生**：椰树 `48h`、竹丛 `36h`、浆果/草药 `28h`、燧石岩 `72h`、贝礁 `20h`（需高潮冲洗）、潮池 `8h` 冷却、海蟹 `24h`、礁鱼 `18h`、外海渔场 `16h`、漂流物 `90s` 上限 6。
- **自由建造、舰队据点与 4 大结局**：**21 座建筑**、**4 名船员**、**4 座外海据点**、**3 条远洋派遣航线**、**4 大结局明信片**，自动持久化至浏览器 `IndexedDB`（`user://saves`，存档 v12，兼容 v9–v11）。
- **自适应立体声音频与子集化中文字体**：6 条 44.1kHz 16-bit 立体声 BGM/环境音 + foley 音效；打包 `Noto Serif/Sans CJK SC` 子集 `.otf`，WebAssembly 零缺字方块。

---

## 二、操作按键

| 按键 | 功能 |
| --- | --- |
| `W A S D` / 方向键 | 移动或操船航行（按住 `Shift` 冲刺，向北走展示背面动画） |
| `E` / `鼠标左键` | 赶海 / 挖喷水眼 / 挖阿橘宝藏 / 抓海蟹 / 交互 / 招募 / 收复据点 |
| `鼠标滚轮` | 缩放 2.5D 视角 |
| `Tab` / `I` | 背包与属性标签合成 / 料理 |
| `B` | 营地与渔港建造菜单（21 座建筑，自动显示潮汐警戒线） |
| `X` | 自由建造拆除回收模式（返还 `75%` 材料，右键/ESC 取消） |
| `F` | 吹响回声海螺（探测最近潮汐回声） |
| `R` | 在庇护所/吊床/篝火旁休息 |
| `1–6` | 快捷栏道具（饮水、进食、料理 Buff、绷带） |
| `M` | 静音开关 |

---

## 三、本地运行、测试与 Web 导出

- **Godot 4.8 编辑器打开**：导入 [project.godot](project.godot) → 按 `F5` 运行。
- **运行全部 128 项无头单元测试**：
  ```bash
  rm -rf /tmp/castaway_test_saves
  godot4 --headless --path . --script res://tests/run_tests.gd
  ```
- **导出单线程 Web 版（无需 COOP/COEP 响应头，可直接部署至 GitHub Pages / itch.io）**：
  ```bash
  mkdir -p dist/web
  godot4 --headless --path . --export-release "Web" dist/web/index.html
  cd dist/web && python3 -m http.server 8000
  ```
  浏览器访问 `http://localhost:8000/` 即可游玩（请勿直接双击打开 `index.html`）。

---

## 四、项目结构

```text
CastawayTideGodot/
├── project.godot               # Godot 4.8 GL Compatibility + 内置 CJK 字体配置
├── export_presets.cfg          # 单线程 Web (HTML5/WebGL) 发布预设
├── assets/
│   ├── audio/                  # 6 条 44.1kHz 16-bit 立体声 BGM 与环境音 (.wav)
│   ├── fonts/                  # 子集化 Noto Serif/Sans CJK SC (.otf)
│   ├── sprites/                # 手绘水彩风角色、建筑、海产与地标精灵 (.png)
│   └── ui/                     # 水彩纸纹与 UI 装饰纹理
├── scenes/
│   └── MainIsland.tscn         # 主场景入口
├── scripts/
│   ├── core/                   # 纯 RefCounted 模拟层（地形/物品/模拟/事件/存档 v11）
│   ├── visual/                 # GPU 潮汐着色器、预烘焙柔影、视锥剔除、夜光与音频
│   ├── ui/                     # 棉纸水彩主题 HUD、图鉴、舰队、悬赏委托与建造面板
│   └── main_island.gd          # 根控制器与输入/节奏交互/相机/截屏管线
└── tests/
    └── run_tests.gd            # 120 项自动化回归与专项验证套件
```
