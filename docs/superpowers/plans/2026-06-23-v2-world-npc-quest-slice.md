# V2 World NPC Quest Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a playable beginner village world scene with player movement, elder interaction, and forest entrance routing into the existing dialogue and battle flow.

**Architecture:** Add a small `scenes/world` and `scripts/world` slice without changing learning, battle, save, or vocabulary services. Use testable world interaction methods so headless tests can verify the new flow without needing physics simulation.

**Tech Stack:** Godot 4.7, GDScript, existing draw-based pixel UI components, existing headless `tests/test_runner.gd`.

---

## File Structure

Create:

- `scripts/world/world_player.gd`: movement-only CharacterBody2D controller using `move_left/right/up/down`.
- `scenes/world/World.gd`: world interaction state, elder hint, forest entrance destination.
- `scenes/world/World.tscn`: beginner village world scene with pixel background, player, elder area, forest area, objective, and hint label.

Modify:

- `tests/test_runner.gd`: add failing V2 world scene and interaction tests.
- `project.godot`: add movement and interact input actions.
- `scenes/ui/RouteSelect.gd`: route beginner selection to `World.tscn`.
- `README.md`: add V2 run/demo note.
- `docs/spec/acceptance.md`: add V2 acceptance bullets.

Do not modify:

- `scripts/learning/*`
- `scripts/battle/battle_state.gd`
- `scripts/player/player_state.gd`
- `scripts/save/save_manager.gd`
- existing vocabulary/quest/story JSON schemas

## Verification Commands

Run throughout:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
```

Expected when complete:

```text
ALL TESTS PASSED
```

Open check:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected: exit code 0 with no fatal scene/script errors.

---

### Task 1: V2 Failing Tests

**Files:**
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add calls in `_initialize()` after `_test_mvp_scenes_include_pixel_backgrounds()`**

```gdscript
	_test_world_scene_exists_and_loads()
	_test_world_interaction_logic()
	_test_world_input_actions_exist()
```

- [ ] **Step 2: Add world tests before `_assert_true()`**

```gdscript
func _test_world_scene_exists_and_loads() -> void:
	var scene_path := "res://scenes/world/World.tscn"
	_assert_true(ResourceLoader.exists(scene_path), "world scene should exist")
	var scene := ResourceLoader.load(scene_path)
	_assert_true(scene is PackedScene, "world scene should load as PackedScene")
	var instance := scene.instantiate()
	var required_nodes := [
		"PixelBackground",
		"Player",
		"ElderArea",
		"ForestEntranceArea",
		"ObjectiveLabel",
		"HintLabel"
	]
	for node_name in required_nodes:
		_assert_true(instance.find_child(node_name, true, false) != null, "world scene should include %s" % node_name)
	instance.queue_free()

func _test_world_interaction_logic() -> void:
	var world_script := ResourceLoader.load("res://scenes/world/World.gd")
	_assert_true(world_script is Script, "world script should load")
	var world = world_script.new()
	_assert_equal(world.interaction_message("elder"), "村长：请找回森林入口旁散落的 word fragments。目标：复习 memory 主题词。", "elder interaction should explain learning goal")
	_assert_equal(world.interaction_destination("forest"), "res://scenes/dialogue/Dialogue.tscn", "forest interaction should enter chapter dialogue")
	_assert_equal(world.interaction_message("unknown"), "", "unknown interaction should have no message")
	_assert_equal(world.interaction_destination("unknown"), "", "unknown interaction should have no destination")

func _test_world_input_actions_exist() -> void:
	var actions := ["move_left", "move_right", "move_up", "move_down", "interact"]
	for action in actions:
		_assert_true(InputMap.has_action(action), "input action should exist: %s" % action)
```

- [ ] **Step 3: Run tests to verify RED**

Run the full test command.

Expected: FAIL because `World.tscn`, `World.gd`, and input actions do not exist yet.

- [ ] **Step 4: Commit**

```powershell
git add tests/test_runner.gd
git commit -m "test: require V2 world interaction slice"
```

---

### Task 2: Input Actions and World Scripts

**Files:**
- Modify: `project.godot`
- Create: `scripts/world/world_player.gd`
- Create: `scenes/world/World.gd`

- [ ] **Step 1: Add input actions to `project.godot`**

Add an `[input]` section if it does not exist. Use Godot keycode events for:

```ini
[input]

move_left={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":65,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194319,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]
}
move_right={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":68,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194321,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]
}
move_up={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":87,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194320,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]
}
move_down={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":83,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194322,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]
}
interact={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":69,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194309,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null), Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":32,"physical_keycode":0,"key_label":0,"unicode":0,"location":0,"echo":false,"script":null)]
}
```

- [ ] **Step 2: Create `scripts/world/world_player.gd`**

```gdscript
extends CharacterBody2D

@export var speed := 180.0

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
```

- [ ] **Step 3: Create `scenes/world/World.gd`**

```gdscript
extends Control

const ELDER_HINT := "村长：请找回森林入口旁散落的 word fragments。目标：复习 memory 主题词。"
const FOREST_DESTINATION := "res://scenes/dialogue/Dialogue.tscn"

var active_interaction := ""

@onready var hint_label: Label = %HintLabel

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	hint_label.text = "靠近村长或森林入口，按 E / Enter / Space 互动"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_perform_interaction()

func interaction_message(interaction_id: String) -> String:
	if interaction_id == "elder":
		return ELDER_HINT
	return ""

func interaction_destination(interaction_id: String) -> String:
	if interaction_id == "forest":
		return FOREST_DESTINATION
	return ""

func _perform_interaction() -> void:
	var message := interaction_message(active_interaction)
	if not message.is_empty():
		hint_label.text = message
		return
	var destination := interaction_destination(active_interaction)
	if not destination.is_empty():
		get_tree().change_scene_to_file(destination)

func _on_elder_area_body_entered(_body: Node2D) -> void:
	active_interaction = "elder"
	hint_label.text = "按 E 与村长交谈"

func _on_elder_area_body_exited(_body: Node2D) -> void:
	if active_interaction == "elder":
		active_interaction = ""
		hint_label.text = "靠近村长或森林入口，按 E / Enter / Space 互动"

func _on_forest_entrance_area_body_entered(_body: Node2D) -> void:
	active_interaction = "forest"
	hint_label.text = "按 E 进入森林入口"

func _on_forest_entrance_area_body_exited(_body: Node2D) -> void:
	if active_interaction == "forest":
		active_interaction = ""
		hint_label.text = "靠近村长或森林入口，按 E / Enter / Space 互动"
```

- [ ] **Step 4: Run tests**

Expected: still FAIL because `World.tscn` does not exist.

- [ ] **Step 5: Commit**

```powershell
git add project.godot scripts/world/world_player.gd scenes/world/World.gd
git commit -m "feat: add world input and interaction logic"
```

---

### Task 3: World Scene

**Files:**
- Create: `scenes/world/World.tscn`

- [ ] **Step 1: Create `scenes/world/World.tscn`**

```ini
[gd_scene load_steps=7 format=3 uid="uid://word_odyssey_world"]

[ext_resource type="Script" path="res://scenes/world/World.gd" id="1"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelBackground.tscn" id="2"]
[ext_resource type="Script" path="res://scripts/world/world_player.gd" id="3"]
[ext_resource type="PackedScene" path="res://scenes/ui/components/PixelSprite.tscn" id="4"]

[sub_resource type="RectangleShape2D" id="RectangleShape2D_elder"]
size = Vector2(120, 120)

[sub_resource type="RectangleShape2D" id="RectangleShape2D_forest"]
size = Vector2(160, 140)

[node name="World" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="PixelBackground" parent="." instance=ExtResource("2")]
background_kind = "village_dialogue"

[node name="WorldLayer" type="Node2D" parent="."]

[node name="Player" type="CharacterBody2D" parent="WorldLayer"]
position = Vector2(640, 430)
script = ExtResource("3")

[node name="PlayerSprite" parent="WorldLayer/Player" instance=ExtResource("4")]
offset_left = -48.0
offset_top = -72.0
offset_right = 48.0
offset_bottom = 24.0
sprite_kind = "player"

[node name="PlayerCollision" type="CollisionShape2D" parent="WorldLayer/Player"]
shape = SubResource("RectangleShape2D_elder")

[node name="ElderArea" type="Area2D" parent="WorldLayer"]
position = Vector2(420, 350)

[node name="ElderCollision" type="CollisionShape2D" parent="WorldLayer/ElderArea"]
shape = SubResource("RectangleShape2D_elder")

[node name="ElderSprite" parent="WorldLayer/ElderArea" instance=ExtResource("4")]
offset_left = -48.0
offset_top = -82.0
offset_right = 48.0
offset_bottom = 14.0
sprite_kind = "elder"

[node name="ForestEntranceArea" type="Area2D" parent="WorldLayer"]
position = Vector2(960, 300)

[node name="ForestCollision" type="CollisionShape2D" parent="WorldLayer/ForestEntranceArea"]
shape = SubResource("RectangleShape2D_forest")

[node name="ForestMarker" type="ColorRect" parent="WorldLayer/ForestEntranceArea"]
offset_left = -80.0
offset_top = -70.0
offset_right = 80.0
offset_bottom = 70.0
color = Color(0.145098, 0.266667, 0.188235, 0.55)

[node name="ObjectiveLabel" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 1
anchors_preset = 10
anchor_right = 1.0
offset_left = 32.0
offset_top = 24.0
offset_right = -32.0
offset_bottom = 64.0
grow_horizontal = 2
text = "目标：与村长交谈，然后前往森林入口"
horizontal_alignment = 1

[node name="HintLabel" type="Label" parent="."]
unique_name_in_owner = true
layout_mode = 1
anchors_preset = 12
anchor_top = 1.0
anchor_right = 1.0
anchor_bottom = 1.0
offset_left = 80.0
offset_top = -76.0
offset_right = -80.0
offset_bottom = -28.0
grow_horizontal = 2
grow_vertical = 0
text = ""
horizontal_alignment = 1

[connection signal="body_entered" from="WorldLayer/ElderArea" to="." method="_on_elder_area_body_entered"]
[connection signal="body_exited" from="WorldLayer/ElderArea" to="." method="_on_elder_area_body_exited"]
[connection signal="body_entered" from="WorldLayer/ForestEntranceArea" to="." method="_on_forest_entrance_area_body_entered"]
[connection signal="body_exited" from="WorldLayer/ForestEntranceArea" to="." method="_on_forest_entrance_area_body_exited"]
```

- [ ] **Step 2: Run tests**

Expected: all new world tests pass unless route select still points directly to dialogue.

- [ ] **Step 3: Commit**

```powershell
git add scenes/world/World.tscn
git commit -m "feat: add beginner village world scene"
```

---

### Task 4: Route Select Integration

**Files:**
- Modify: `scenes/ui/RouteSelect.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add a route select test**

Add call after `_test_world_input_actions_exist()`:

```gdscript
	_test_route_select_enters_world_scene()
```

Add function before `_assert_true()`:

```gdscript
func _test_route_select_enters_world_scene() -> void:
	var script := ResourceLoader.load("res://scenes/ui/RouteSelect.gd")
	_assert_true(script is Script, "route select script should load")
	var route_select = script.new()
	_assert_equal(route_select.beginner_destination_scene(), "res://scenes/world/World.tscn", "beginner route should enter world scene")
```

- [ ] **Step 2: Run tests to verify RED**

Expected: FAIL because `beginner_destination_scene()` does not exist.

- [ ] **Step 3: Update `scenes/ui/RouteSelect.gd`**

Replace the final scene transition with a helper:

```gdscript
func beginner_destination_scene() -> String:
	return "res://scenes/world/World.tscn"
```

Use it:

```gdscript
	get_tree().change_scene_to_file(beginner_destination_scene())
```

- [ ] **Step 4: Run tests to verify GREEN**

Expected:

```text
ALL TESTS PASSED
```

- [ ] **Step 5: Commit**

```powershell
git add tests/test_runner.gd scenes/ui/RouteSelect.gd
git commit -m "feat: route beginner selection through world"
```

---

### Task 5: V2 Docs and Final Verification

**Files:**
- Modify: `README.md`
- Modify: `docs/spec/acceptance.md`

- [ ] **Step 1: Update README**

Append:

```markdown
## V2 World Slice

V2 adds a beginner village exploration scene before the chapter dialogue and battle flow.

Demo path:

```text
New game -> beginner route -> village world -> talk to elder -> forest entrance -> chapter dialogue -> Mist Monster battle -> result -> save -> home
```
```

- [ ] **Step 2: Update acceptance docs**

Append:

```markdown
## V2 World Slice Acceptance

- Beginner route enters `World.tscn`.
- World scene includes player, elder interaction area, forest entrance area, objective label, and hint label.
- Player movement input actions exist for WASD and arrow-key style movement.
- Interact action exists for E, Enter, and Space.
- Elder interaction displays the learning goal.
- Forest entrance interaction routes to chapter dialogue.
- Existing MVP learning, battle, result, and save tests still pass.
```

- [ ] **Step 3: Run final verification**

Run:

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
git status --short
```

Expected: tests pass, open check exits 0, only docs changed before commit.

- [ ] **Step 4: Commit**

```powershell
git add README.md docs/spec/acceptance.md
git commit -m "docs: document V2 world slice acceptance"
```

---

### Task 6: Push V2 Branch

**Files:**
- No edits.

- [ ] **Step 1: Verify branch**

```powershell
git status --short --branch
git log --oneline -8
```

Expected: clean `v2-world-npc-quest-slice` branch.

- [ ] **Step 2: Push branch**

```powershell
git push -u origin HEAD
```

Expected: branch pushed to GitHub.

- [ ] **Step 3: Report**

Report branch, latest commit, test result, and any manual visual verification limits.
