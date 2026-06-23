# Word Odyssey（单词奇旅）

剧情驱动式英语单词学习 RPG，使用 Godot 4 开发。

当前版本是可运行 MVP：

- 创建角色
- 选择新手学院路线
- 第一章剧情
- Mist Monster 单词战斗
- 战斗结算
- 本地存档
- JSON 词库、任务、剧情
- Godot headless 自动测试

## 运行

本地已下载 Godot 4.7 到 `tools/godot/`。该目录被 `.gitignore` 排除，不上传到 GitHub。

```powershell
& ".\tools\godot\Godot_v4.7-stable_win64.exe" --path .
```

如果从 GitHub 克隆项目，需要自行安装 Godot 4.x，然后在项目根目录运行：

```powershell
godot --path .
```

## 测试

```powershell
& ".\tools\godot\Godot_v4.7-stable_win64_console.exe" --headless --path . --script tests/test_runner.gd
```

期望输出：

```text
ALL TESTS PASSED
```

## 规划

长期方向是原创田园像素 + 方块层次融合的英语学习 RPG。

路线：

```text
V1 像素画面重做
V2 地图/NPC/任务
V3 学习系统扩展
V4 六路线章节
V5 AI/考试副本
V6 收集与排行榜
```

详细设计见：

- `docs/superpowers/specs/2026-06-21-word-odyssey-mvp-design.md`
- `docs/superpowers/specs/2026-06-23-word-odyssey-long-term-roadmap-design.md`

## Visual Direction

V1 visual direction is original pastoral pixel RPG with block-like terrain depth.

The project does not use commercial game assets. Pixel backgrounds and placeholder sprites are drawn in Godot with original shapes and palettes so they can later be replaced with hand-made Aseprite/LibreSprite assets.

## V2 World Slice

V2 adds a beginner village exploration scene before the chapter dialogue and battle flow.

Demo path:

```text
New game -> beginner route -> village world -> talk to elder -> forest entrance -> chapter dialogue -> Mist Monster battle -> result -> save -> home
```
