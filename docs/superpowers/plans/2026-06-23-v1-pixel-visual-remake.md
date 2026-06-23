# V1 Pixel Visual Remake Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Upgrade the current Word Odyssey MVP from plain UI screens to an original pastoral pixel RPG presentation with block-like terrain depth while preserving the existing playable flow.

**Architecture:** Add reusable Godot UI components for pixel backgrounds, pixel panels, and simple sprite stand-ins, then refit each existing scene around those components. Keep gameplay logic in existing services; visual scripts must not duplicate vocabulary, battle, save, or quest rules.

**Tech Stack:** Godot 4.7, GDScript, Control `_draw()` pixel-art components, existing JSON data, existing `tests/test_runner.gd` headless tests.

---

## File Structure

Create:

- `scripts/ui/pixel_palette.gd`: shared color constants and style helpers.
- `scripts/ui/pixel_background.gd`: draws original pixel backgrounds for `main_menu`, `route_select`, `village_dialogue`, `forest_battle`, `result`, and `home`.
- `scripts/ui/pixel_panel.gd`: reusable parchment/wood pixel panel behind UI content.
- `scripts/ui/pixel_sprite.gd`: simple draw-based placeholder sprites for player, elder, Mist Monster, and word spirit.
- `scenes/ui/components/PixelBackground.tscn`: reusable background scene.
- `scenes/ui/components/PixelPanel.tscn`: reusable panel scene.
- `scenes/ui/components/PixelSprite.tscn`: reusable sprite scene.

Modify:

- `tests/test_runner.gd`: add scene/component visual structure tests.
- `scenes/ui/MainMenu.tscn`
- `scenes/ui/RouteSelect.tscn`
- `scenes/dialogue/Dialogue.tscn`
- `scenes/battle/Battle.tscn`
- `scenes/ui/Result.tscn`
- `scenes/ui/Home.tscn`
- `project.godot`: add viewport pixel stretch settings if needed.
- `README.md`
- `docs/spec/acceptance.md`

Do not change:

- `scripts/learning/*`
- `scripts/battle/battle_state.gd`
- `scripts/player/player_state.gd`
- `scripts/save/save_manager.gd`
- existing JSON schemas

## Verification Commands

Use these commands throughout:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected:

```text
ALL TESTS PASSED
```

Open check:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected: exit code 0 with no fatal scene/script errors.

---

### Task 1: Pixel UI Component Tests

**Files:**
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing visual component tests**

Add these calls in `_initialize()` after `_test_mvp_scenes_exist_and_load()`:

```gdscript
	_test_pixel_visual_components_exist_and_load()
	_test_mvp_scenes_include_pixel_backgrounds()
```

Add these test functions before `_assert_true`:

```gdscript
func _test_pixel_visual_components_exist_and_load() -> void:
	var script_paths := [
		"res://scripts/ui/pixel_palette.gd",
		"res://scripts/ui/pixel_background.gd",
		"res://scripts/ui/pixel_panel.gd",
		"res://scripts/ui/pixel_sprite.gd"
	]
	for script_path in script_paths:
		_assert_true(ResourceLoader.exists(script_path), "pixel UI script should exist: %s" % script_path)
		var script := ResourceLoader.load(script_path)
		_assert_true(script is Script, "pixel UI script should load: %s" % script_path)

	var scene_paths := [
		"res://scenes/ui/components/PixelBackground.tscn",
		"res://scenes/ui/components/PixelPanel.tscn",
		"res://scenes/ui/components/PixelSprite.tscn"
	]
	for scene_path in scene_paths:
		_assert_true(ResourceLoader.exists(scene_path), "pixel UI component scene should exist: %s" % scene_path)
		var scene := ResourceLoader.load(scene_path)
		_assert_true(scene is PackedScene, "pixel UI component scene should load: %s" % scene_path)

func _test_mvp_scenes_include_pixel_backgrounds() -> void:
	var scene_paths := [
		"res://scenes/ui/MainMenu.tscn",
		"res://scenes/ui/RouteSelect.tscn",
		"res://scenes/dialogue/Dialogue.tscn",
		"res://scenes/battle/Battle.tscn",
		"res://scenes/ui/Result.tscn",
		"res://scenes/ui/Home.tscn"
	]
	for scene_path in scene_paths:
		var scene: PackedScene = ResourceLoader.load(scene_path)
		var instance := scene.instantiate()
		var pixel_background := instance.find_child("PixelBackground", true, false)
		var content_panel := instance.find_child("ContentPanel", true, false)
		_assert_true(pixel_background != null, "scene should include PixelBackground: %s" % scene_path)
		_assert_true(content_panel != null, "scene should include ContentPanel: %s" % scene_path)
		instance.queue_free()
```

- [ ] **Step 2: Run tests to verify RED**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because pixel UI scripts/component scenes do not exist and MVP scenes do not include `PixelBackground`/`ContentPanel`.

- [ ] **Step 3: Commit**

```powershell
git add tests/test_runner.gd
git commit -m "test: require pixel visual components"
```

---

### Task 2: Pixel Palette and Draw Components

**Files:**
- Create: `scripts/ui/pixel_palette.gd`
- Create: `scripts/ui/pixel_background.gd`
- Create: `scripts/ui/pixel_panel.gd`
- Create: `scripts/ui/pixel_sprite.gd`
- Create: `scenes/ui/components/PixelBackground.tscn`
- Create: `scenes/ui/components/PixelPanel.tscn`
- Create: `scenes/ui/components/PixelSprite.tscn`

- [ ] **Step 1: Create `scripts/ui/pixel_palette.gd`**

```gdscript
extends RefCounted

const OUTLINE := Color("#2a1c18")
const WOOD_DARK := Color("#5b3425")
const WOOD := Color("#8b5a36")
const WOOD_LIGHT := Color("#c58a52")
const PARCHMENT := Color("#f0d69b")
const PARCHMENT_SHADOW := Color("#b9854a")
const GRASS_DARK := Color("#3f7c46")
const GRASS := Color("#69ad5a")
const GRASS_LIGHT := Color("#8ccf68")
const SKY := Color("#83c8e5")
const WATER := Color("#3f86c8")
const STONE := Color("#7f8794")
const ROOF := Color("#8e3f31")
const WALL := Color("#d3a45c")
const FIELD := Color("#adbd5a")
const FLOWER := Color("#e8d45c")
const MAGIC := Color("#6f7dff")
const MIST := Color("#8f91aa")
const TEXT_DARK := Color("#2f251f")
const TEXT_LIGHT := Color("#f6e8c8")
```

- [ ] **Step 2: Create `scripts/ui/pixel_background.gd`**

```gdscript
extends Control

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("main_menu", "route_select", "village_dialogue", "forest_battle", "result", "home") var background_kind := "main_menu"
@export var virtual_width := 320
@export var virtual_height := 180

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var scale := min(size.x / float(virtual_width), size.y / float(virtual_height))
	var origin := (size - Vector2(virtual_width, virtual_height) * scale) * 0.5
	draw_set_transform(origin, 0.0, Vector2(scale, scale))
	_draw_pixel_scene()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _tile(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw_pixel_scene() -> void:
	_tile(0, 0, virtual_width, virtual_height, Palette.SKY)
	match background_kind:
		"main_menu":
			_draw_village(true)
		"route_select":
			_draw_route_field()
		"village_dialogue":
			_draw_village(false)
		"forest_battle":
			_draw_forest_battle()
		"result":
			_draw_result_glade()
		"home":
			_draw_home_room()

func _draw_village(with_title_space: bool) -> void:
	_tile(0, 58, virtual_width, 122, Palette.GRASS)
	_tile(0, 122, virtual_width, 18, Palette.GRASS_LIGHT)
	_tile(0, 108, virtual_width, 18, Palette.WOOD_LIGHT)
	_tile(136, 58, 34, 122, Palette.WOOD_LIGHT)
	_draw_house(28, 64, 52, 38)
	_draw_house(210, 55, 68, 48)
	_tile(230, 124, 90, 56, Palette.WATER)
	_tile(238, 118, 74, 8, Palette.GRASS_LIGHT)
	_draw_tree(14, 74)
	_draw_tree(92, 130)
	_draw_tree(282, 96)
	_draw_field(184, 122)
	if with_title_space:
		_tile(42, 18, 236, 28, Color(0, 0, 0, 0.18))

func _draw_route_field() -> void:
	_tile(0, 52, virtual_width, 128, Palette.GRASS_DARK)
	_tile(0, 100, virtual_width, 22, Palette.WOOD_LIGHT)
	for i in range(6):
		_draw_sign(22 + i * 47, 74, i == 0)
	_draw_tree(12, 118)
	_draw_tree(284, 116)

func _draw_forest_battle() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#274333"))
	_tile(0, 106, virtual_width, 74, Palette.GRASS_DARK)
	for x in range(0, 320, 34):
		_draw_tree(x, 38 + int(x % 3) * 8)
	_tile(32, 122, 92, 28, Color("#496b42"))
	_tile(200, 118, 92, 34, Color("#496b42"))
	_tile(0, 150, virtual_width, 30, Color("#203226"))

func _draw_result_glade() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#314d3d"))
	_tile(0, 98, virtual_width, 82, Palette.GRASS)
	_tile(56, 70, 208, 72, Color("#6e9a58"))
	_draw_tree(20, 54)
	_draw_tree(270, 54)
	_tile(145, 84, 30, 32, Palette.MAGIC)

func _draw_home_room() -> void:
	_tile(0, 0, virtual_width, virtual_height, Color("#3a2922"))
	_tile(0, 112, virtual_width, 68, Palette.WOOD)
	_tile(24, 38, 78, 52, Palette.WALL)
	_tile(28, 42, 70, 10, Palette.ROOF)
	_tile(206, 42, 70, 42, Palette.PARCHMENT)
	_tile(214, 50, 54, 4, Palette.WOOD)
	_tile(214, 62, 42, 4, Palette.WOOD)

func _draw_house(x: int, y: int, w: int, h: int) -> void:
	_tile(x, y, w, 10, Palette.ROOF)
	_tile(x + 6, y + 10, w - 12, h - 10, Palette.WALL)
	_tile(x + w / 2 - 4, y + h - 16, 8, 16, Palette.WOOD_DARK)
	_tile(x + 10, y + 20, 10, 8, Palette.SKY)

func _draw_tree(x: int, y: int) -> void:
	_tile(x + 10, y + 22, 8, 20, Palette.WOOD_DARK)
	_tile(x, y + 10, 28, 22, Palette.GRASS_DARK)
	_tile(x + 4, y, 22, 18, Palette.GRASS)
	_tile(x + 9, y + 4, 12, 8, Palette.GRASS_LIGHT)

func _draw_field(x: int, y: int) -> void:
	_tile(x, y, 42, 34, Palette.FIELD)
	for row in range(3):
		for col in range(4):
			_tile(x + 6 + col * 9, y + 6 + row * 8, 4, 5, Palette.GRASS_DARK)

func _draw_sign(x: int, y: int, active: bool) -> void:
	var color := Palette.PARCHMENT if active else Palette.STONE
	_tile(x + 12, y + 26, 6, 20, Palette.WOOD_DARK)
	_tile(x, y, 30, 24, color)
	_tile(x, y, 30, 3, Palette.OUTLINE)
	_tile(x, y + 21, 30, 3, Palette.OUTLINE)
```

- [ ] **Step 3: Create `scripts/ui/pixel_panel.gd`**

```gdscript
extends PanelContainer

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("parchment", "wood") var panel_kind := "parchment"

func _ready() -> void:
	add_theme_stylebox_override("panel", _make_stylebox())

func _make_stylebox() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.PARCHMENT if panel_kind == "parchment" else Palette.WOOD
	box.border_color = Palette.OUTLINE
	box.border_width_left = 4
	box.border_width_right = 4
	box.border_width_top = 4
	box.border_width_bottom = 4
	box.corner_radius_top_left = 0
	box.corner_radius_top_right = 0
	box.corner_radius_bottom_left = 0
	box.corner_radius_bottom_right = 0
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 18
	box.content_margin_bottom = 18
	box.shadow_color = Color(0, 0, 0, 0.25)
	box.shadow_size = 4
	return box
```

- [ ] **Step 4: Create `scripts/ui/pixel_sprite.gd`**

```gdscript
extends Control

const Palette := preload("res://scripts/ui/pixel_palette.gd")

@export_enum("player", "elder", "mist_monster", "word_spirit") var sprite_kind := "player"

func _ready() -> void:
	custom_minimum_size = Vector2(96, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var scale := min(size.x / 48.0, size.y / 48.0)
	var origin := (size - Vector2(48, 48) * scale) * 0.5
	draw_set_transform(origin, 0.0, Vector2(scale, scale))
	match sprite_kind:
		"player":
			_draw_player()
		"elder":
			_draw_elder()
		"mist_monster":
			_draw_mist_monster()
		"word_spirit":
			_draw_word_spirit()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _px(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw_player() -> void:
	_px(18, 6, 12, 8, Color("#2f5fb8"))
	_px(16, 14, 16, 10, Color("#f0bf8c"))
	_px(14, 24, 20, 16, Color("#3f6fd6"))
	_px(16, 40, 6, 6, Palette.WOOD_DARK)
	_px(28, 40, 6, 6, Palette.WOOD_DARK)

func _draw_elder() -> void:
	_px(17, 6, 14, 8, Color("#d8d8c8"))
	_px(15, 14, 18, 10, Color("#edc093"))
	_px(13, 24, 22, 18, Color("#7a4ba3"))
	_px(12, 38, 24, 5, Color("#d8d8c8"))

func _draw_mist_monster() -> void:
	_px(10, 16, 30, 20, Palette.MIST)
	_px(6, 22, 38, 14, Color("#73758f"))
	_px(16, 22, 5, 5, Color("#1d1c2e"))
	_px(30, 22, 5, 5, Color("#1d1c2e"))
	_px(20, 34, 12, 4, Color("#4f5068"))

func _draw_word_spirit() -> void:
	_px(18, 10, 14, 14, Palette.MAGIC)
	_px(14, 18, 22, 18, Color("#9be3ff"))
	_px(21, 17, 3, 3, Color("#102040"))
	_px(29, 17, 3, 3, Color("#102040"))
	_px(12, 36, 26, 4, Color("#ffffff"))
```

- [ ] **Step 5: Create component scenes**

Create `scenes/ui/components/PixelBackground.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_pixel_background"]

[ext_resource type="Script" path="res://scripts/ui/pixel_background.gd" id="1"]

[node name="PixelBackground" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
mouse_filter = 2
script = ExtResource("1")
```

Create `scenes/ui/components/PixelPanel.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_pixel_panel"]

[ext_resource type="Script" path="res://scripts/ui/pixel_panel.gd" id="1"]

[node name="ContentPanel" type="PanelContainer"]
layout_mode = 2
script = ExtResource("1")
```

Create `scenes/ui/components/PixelSprite.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_pixel_sprite"]

[ext_resource type="Script" path="res://scripts/ui/pixel_sprite.gd" id="1"]

[node name="PixelSprite" type="Control"]
custom_minimum_size = Vector2(96, 96)
layout_mode = 2
mouse_filter = 2
script = ExtResource("1")
```

- [ ] **Step 6: Run tests to verify partial GREEN**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected: tests still FAIL only on MVP scenes missing `PixelBackground` and `ContentPanel`; pixel component scripts/scenes should now pass.

- [ ] **Step 7: Commit**

```powershell
git add scripts/ui scenes/ui/components
git commit -m "feat: add pixel visual components"
```

---

### Task 3: Main Menu and Route Select Visual Remake

**Files:**
- Modify: `scenes/ui/MainMenu.tscn`
- Modify: `scenes/ui/RouteSelect.tscn`

- [ ] **Step 1: Update Main Menu scene**

Replace the root children in `scenes/ui/MainMenu.tscn` so the root contains:

```ini
[ext_resource type="Script" path="res://scenes/ui/MainMenu.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelBackground.tscn" id="2"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelPanel.tscn" id="3"]

[node name="PixelBackground" parent="." instance=ExtResource("2")]
background_kind = "main_menu"

[node name="ContentPanel" parent="." instance=ExtResource("3")]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -280.0
offset_top = -170.0
offset_right = 280.0
offset_bottom = 180.0
grow_horizontal = 2
grow_vertical = 2
```

Move the existing `VBox` under `ContentPanel`, preserving:

- `Title`
- `NameInput`
- `StartButton`
- `ContinueButton`
- `MessageLabel`
- button signal connections

Set these text values:

```ini
[node name="Title" type="Label" parent="ContentPanel/VBox"]
text = "Word Odyssey 单词奇旅"

[node name="NameInput" type="LineEdit" parent="ContentPanel/VBox"]
placeholder_text = "输入守护者名字"

[node name="StartButton" type="Button" parent="ContentPanel/VBox"]
text = "开始旅程"

[node name="ContinueButton" type="Button" parent="ContentPanel/VBox"]
text = "继续游戏"
```

- [ ] **Step 2: Update Route Select scene**

Add these ext resources:

```ini
[ext_resource type="Script" path="res://scenes/ui/RouteSelect.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelBackground.tscn" id="2"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelPanel.tscn" id="3"]
```

Add background:

```ini
[node name="PixelBackground" parent="." instance=ExtResource("2")]
background_kind = "route_select"
```

Rename the current `Panel` node to `ContentPanel`, make it instance `PixelPanel.tscn`, and keep all route buttons under `ContentPanel/VBox`.

Keep locked route buttons disabled:

```ini
disabled = true
```

- [ ] **Step 3: Run tests**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected: tests still FAIL only for Dialogue/Battle/Result/Home missing `PixelBackground`/`ContentPanel`.

- [ ] **Step 4: Open check**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected: exit code 0 with no fatal parse errors.

- [ ] **Step 5: Commit**

```powershell
git add scenes/ui/MainMenu.tscn scenes/ui/RouteSelect.tscn
git commit -m "feat: remake menu screens with pixel visuals"
```

---

### Task 4: Dialogue and Battle Visual Remake

**Files:**
- Modify: `scenes/dialogue/Dialogue.tscn`
- Modify: `scenes/battle/Battle.tscn`

- [ ] **Step 1: Update Dialogue scene**

Add these resources:

```ini
[ext_resource type="Script" path="res://scenes/dialogue/Dialogue.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelBackground.tscn" id="2"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelPanel.tscn" id="3"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelSprite.tscn" id="4"]
```

Add:

```ini
[node name="PixelBackground" parent="." instance=ExtResource("2")]
background_kind = "village_dialogue"

[node name="ElderSprite" parent="." instance=ExtResource("4")]
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -390.0
offset_top = -210.0
offset_right = -294.0
offset_bottom = -114.0
grow_horizontal = 2
grow_vertical = 0
sprite_kind = "elder"

[node name="ContentPanel" parent="." instance=ExtResource("3")]
layout_mode = 1
anchors_preset = 7
anchor_left = 0.5
anchor_top = 1.0
anchor_right = 0.5
anchor_bottom = 1.0
offset_left = -360.0
offset_top = -190.0
offset_right = 360.0
offset_bottom = -28.0
grow_horizontal = 2
grow_vertical = 0
```

Move `VBox` under `ContentPanel`.

- [ ] **Step 2: Update Battle scene**

Add these resources:

```ini
[ext_resource type="Script" path="res://scenes/battle/Battle.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelBackground.tscn" id="2"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelPanel.tscn" id="3"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelSprite.tscn" id="4"]
```

Add:

```ini
[node name="PixelBackground" parent="." instance=ExtResource("2")]
background_kind = "forest_battle"

[node name="PlayerSprite" parent="." instance=ExtResource("4")]
layout_mode = 1
anchors_preset = 1
anchor_left = 0.0
anchor_right = 0.0
offset_left = 170.0
offset_top = 250.0
offset_right = 266.0
offset_bottom = 346.0
sprite_kind = "player"

[node name="BossSprite" parent="." instance=ExtResource("4")]
layout_mode = 1
anchors_preset = 1
anchor_left = 0.0
anchor_right = 0.0
offset_left = 930.0
offset_top = 245.0
offset_right = 1042.0
offset_bottom = 357.0
sprite_kind = "mist_monster"

[node name="ContentPanel" parent="." instance=ExtResource("3")]
layout_mode = 1
anchors_preset = 12
anchor_top = 1.0
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = 110.0
offset_top = -270.0
offset_right = -110.0
offset_bottom = -26.0
grow_horizontal = 2
grow_vertical = 0
```

Move the existing `VBox` under `ContentPanel`.

- [ ] **Step 3: Run tests**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected: tests still FAIL only for Result/Home missing `PixelBackground`/`ContentPanel`.

- [ ] **Step 4: Commit**

```powershell
git add scenes/dialogue/Dialogue.tscn scenes/battle/Battle.tscn
git commit -m "feat: remake dialogue and battle with pixel visuals"
```

---

### Task 5: Result and Home Visual Remake

**Files:**
- Modify: `scenes/ui/Result.tscn`
- Modify: `scenes/ui/Home.tscn`

- [ ] **Step 1: Update Result scene**

Add `PixelBackground` with `background_kind = "result"` and replace the old `Panel` with `ContentPanel` instance of `PixelPanel.tscn`. Preserve:

- `SummaryLabel`
- `HomeButton`
- `_on_home_button_pressed` signal

Use centered offsets:

```ini
offset_left = -360.0
offset_top = -230.0
offset_right = 360.0
offset_bottom = 230.0
```

- [ ] **Step 2: Update Home scene**

Add `PixelBackground` with `background_kind = "home"` and replace the old `Panel` with `ContentPanel` instance of `PixelPanel.tscn`. Preserve:

- `StatusLabel`
- `ContinueButton`
- `_on_continue_button_pressed` signal

Use centered offsets:

```ini
offset_left = -360.0
offset_top = -230.0
offset_right = 360.0
offset_bottom = 230.0
```

- [ ] **Step 3: Run tests to verify GREEN**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected:

```text
ALL TESTS PASSED
```

- [ ] **Step 4: Open check**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected: exit code 0 with no fatal scene/script errors.

- [ ] **Step 5: Commit**

```powershell
git add scenes/ui/Result.tscn scenes/ui/Home.tscn
git commit -m "feat: remake result and home screens with pixel visuals"
```

---

### Task 6: Pixel Scaling and Visual Documentation

**Files:**
- Modify: `project.godot`
- Modify: `README.md`
- Modify: `docs/spec/acceptance.md`
- Modify: `docs/superpowers/specs/2026-06-23-word-odyssey-long-term-roadmap-design.md`

- [ ] **Step 1: Add pixel scaling settings to `project.godot`**

Ensure display settings include:

```ini
[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[rendering]

textures/canvas_textures/default_texture_filter=0
```

If `[rendering]` already exists, add only the texture filter line.

- [ ] **Step 2: Update `README.md`**

Add this section:

```markdown
## Visual Direction

V1 visual direction is original pastoral pixel RPG with block-like terrain depth.

The project does not use commercial game assets. Pixel backgrounds and placeholder sprites are drawn in Godot with original shapes and palettes so they can later be replaced with hand-made Aseprite/Libresprite assets.
```

- [ ] **Step 3: Update `docs/spec/acceptance.md`**

Add V1 acceptance bullets:

```markdown
## V1 Pixel Visual Acceptance

- Main menu includes a pixel village background.
- Route select includes pixel route signage and locked route previews.
- Dialogue scene includes village background and elder sprite placeholder.
- Battle scene includes forest clearing background, player sprite placeholder, and Mist Monster sprite placeholder.
- Result and home screens use pixel UI panels.
- All MVP scenes include `PixelBackground` and `ContentPanel`.
- Automated tests pass after the visual remake.
```

- [ ] **Step 4: Run final verification**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
git status --short
```

Expected:

```text
ALL TESTS PASSED
```

The open check exits 0. `git status --short` shows only intentional documentation/project config changes before commit.

- [ ] **Step 5: Commit**

```powershell
git add project.godot README.md docs/spec/acceptance.md docs/superpowers/specs/2026-06-23-word-odyssey-long-term-roadmap-design.md
git commit -m "docs: document V1 pixel visual acceptance"
```

---

### Task 7: Push V1 Branch

**Files:**
- No file edits.

- [ ] **Step 1: Verify branch state**

Run:

```powershell
git status --short --branch
git log --oneline -6
```

Expected: clean working tree on the V1 branch, with commits from Tasks 1-6.

- [ ] **Step 2: Push branch**

Run:

```powershell
git push -u origin HEAD
```

Expected: branch pushed to GitHub.

- [ ] **Step 3: Report**

Report:

- branch name
- latest commit
- test result
- any manual visual verification limits

