# 《潮汐孤岛 · 渔港物语 · Castaway Tide》

> **Godot 4.8-stable** · 手绘水彩 2.5D 治愈系赶海出海与渔港经营游戏（`gl_compatibility` / WebAssembly HTML5）

- **在线试玩（GitHub Pages）**：https://htobty.github.io/castaway-tide/
- **发行下载（Releases）**：https://github.com/htobty/castaway-tide/releases/tag/v1.0.0-web

---

## 一、核心玩法与内容体量（v1.0.0-web）

- **实时半日潮汐与赶海出海**：高潮淹没沙洲，退潮露出 16 处赶海潮池（含西迷雾环礁潮池），乘筏/渔船在 10 处深海渔场撒网捕鱼；`boat_tier`（Lv.1–Lv.3）提升航速与稀有鱼爆率。
- **交易、料理与双 Buff**：**48 种物品**、**20 条配方**（含终局海鲜料理 `金枪鱼刺身拼盘` / `翡翠珍珠海皇煲`），每日热销 `1.5×` 报价。
- **自由建造与渔港装扮**：**21 座建筑**（`渔港经营` / `装饰盛景` / `生存航海` 分类 + `[X]` 拆除返还 `75%`），含海港货栈（每日收益 `+35%`）、贝壳泉、扶桑花门、海港路灯（视口内最近 14 盏暖光源动态渲染）与港主灯碑。
- **舰队招募、远洋派遣与群岛据点**：**4 名各具特长的船员**（阿浪/老舵手/铁锤阿木/红巾海燕）、**4 座外海据点**（东礁/南珊瑚/西迷雾/北灯塔）、**3 条远洋派遣航线**（近海拖网/珊瑚打捞/远洋护航）与 2 项 M3 海域事件（红蟹海盗袭扰/深海古钟现世）。
- **双模式与 4 大结局**：支持治愈悠闲模式与经典生存挑战模式，包含 `4` 大结局明信片证书（含终极结局 **`HarborLordVictory` · 5★ 群岛港主**），自动持久化至浏览器 `IndexedDB`（`user://saves`）。
- **自适应立体声音频**：6 条 44.1kHz 16-bit 立体声 BGM 与海浪/细雨环境音 + 柔和 foley 音效（含剧情压低音量与混音调节）。
- **内置子集化中文字体**：打包 `Noto Serif CJK SC`（Regular/Bold）与 `Noto Sans CJK SC`（Bold）子集 `.otf`，确保浏览器 WebAssembly 环境中文字体清晰渲染、无缺字方块。

---

## 二、操作按键

| 按键 | 功能 |
| --- | --- |
| `W A S D` / 方向键 | 移动或操船航行（按住 `Shift` 冲刺） |
| `E` / `鼠标左键` | 赶海 / 捕鱼 / 交互 / 招募 / 收复据点 / 领远征战利品 |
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
- **运行全部 108 项无头单元测试**：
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
│   ├── core/                   # 纯 RefCounted 模拟层（地形/物品/模拟/事件/存档 v10）
│   ├── visual/                 # GPU 潮汐着色器、预烘焙柔影、视锥剔除、夜光与音频
│   ├── ui/                     # 棉纸水彩主题 HUD、图鉴、舰队与建造面板
│   └── main_island.gd          # 根控制器与输入/相机/截屏管线
└── tests/
    └── run_tests.gd            # 108 项自动化回归与专项验证套件
```
