# V2 World Task Dialogue Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a pixel NPC dialogue panel and simple elder-gated forest entrance state to the beginner village world.

**Architecture:** Keep state local to `World.gd` with pure helper methods covered by headless tests. Add dialogue UI nodes to `World.tscn` and reuse the existing `PixelPanel` component.

**Tech Stack:** Godot 4.7, GDScript, existing pixel UI components, existing `tests/test_runner.gd`.

---

## File Structure

Modify:

- `tests/test_runner.gd`: add failing tests for world task gating and dialogue panel nodes.
- `scenes/world/World.gd`: add `elder_briefing_complete`, pure outcome helpers, dialogue panel behavior, close button handler.
- `scenes/world/World.tscn`: add `DialoguePanel`, `DialogueSpeakerLabel`, `DialogueTextLabel`, `DialogueCloseButton`.
- `docs/spec/acceptance.md`: add V2-2 acceptance bullets.

Do not modify:

- learning, battle, player, save services
- vocabulary/quest/story JSON schemas

## Verification Commands

```powershell
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --script tests/test_runner.gd
& '.\tools\godot\Godot_v4.7-stable_win64_console.exe' --headless --path . --quit-after 2
```

Expected when complete:

```text
ALL TESTS PASSED
```

---

### Task 1: Failing Tests

**Files:**
- Modify: `tests/test_runner.gd`

- [ ] Add calls after `_test_world_formats_quest_status()`:

```gdscript
	_test_world_scene_includes_dialogue_panel()
	_test_world_task_gate_outcomes()
```

- [ ] Add tests before `_assert_true()`:

```gdscript
func _test_world_scene_includes_dialogue_panel() -> void:
	var scene: PackedScene = ResourceLoader.load("res://scenes/world/World.tscn")
	var instance: Node = scene.instantiate()
	var required_nodes := ["DialoguePanel", "DialogueSpeakerLabel", "DialogueTextLabel", "DialogueCloseButton"]
	for node_name in required_nodes:
		_assert_true(instance.find_child(node_name, true, false) != null, "world scene should include %s" % node_name)
	instance.free()

func _test_world_task_gate_outcomes() -> void:
	var world_script := ResourceLoader.load("res://scenes/world/World.gd")
	_assert_true(world_script is Script, "world script should load for task gate")
	if world_script is Script:
		var world = world_script.new()
		_assert_true(world.has_method("interaction_outcome"), "world should expose interaction outcomes")
		_assert_true(world.has_method("objective_text"), "world should expose objective text")
		if world.has_method("interaction_outcome"):
			var locked: Dictionary = world.interaction_outcome("forest", false)
			_assert_equal(locked.get("destination", ""), "", "forest should be locked before elder briefing")
			_assert_true(str(locked.get("message", "")).contains("村长"), "locked forest message should mention elder")
			var elder: Dictionary = world.interaction_outcome("elder", false)
			_assert_true(bool(elder.get("complete_elder", false)), "elder outcome should complete briefing")
			_assert_true(str(elder.get("speaker", "")).contains("村长"), "elder outcome should identify speaker")
			var unlocked: Dictionary = world.interaction_outcome("forest", true)
			_assert_equal(unlocked.get("destination", ""), "res://scenes/dialogue/Dialogue.tscn", "forest should unlock after elder briefing")
		if world.has_method("objective_text"):
			_assert_true(world.objective_text(false).contains("村长"), "initial objective should direct player to elder")
			_assert_true(world.objective_text(true).contains("森林"), "unlocked objective should direct player to forest")
		world.free()
```

- [ ] Run tests and verify RED.
- [ ] Commit:

```powershell
git add tests/test_runner.gd
git commit -m "test: require world task gate dialogue"
```

### Task 2: World Task Gate Logic

**Files:**
- Modify: `scenes/world/World.gd`

- [ ] Add state and helper methods:

```gdscript
const FOREST_LOCKED_HINT := "请先与村长交谈，了解 memory 主题词任务。"

var elder_briefing_complete := false

func objective_text(elder_done: bool) -> String:
	return "目标：前往森林入口" if elder_done else "目标：先与村长交谈"

func interaction_outcome(interaction_id: String, elder_done: bool) -> Dictionary:
	if interaction_id == "elder":
		return {
			"speaker": "村长",
			"message": ELDER_HINT,
			"destination": "",
			"complete_elder": true
		}
	if interaction_id == "forest" and elder_done:
		return {
			"speaker": "",
			"message": "",
			"destination": FOREST_DESTINATION,
			"complete_elder": false
		}
	if interaction_id == "forest":
		return {
			"speaker": "",
			"message": FOREST_LOCKED_HINT,
			"destination": "",
			"complete_elder": false
		}
	return {
		"speaker": "",
		"message": "",
		"destination": "",
		"complete_elder": false
	}
```

- [ ] Update `_perform_interaction()` to use `interaction_outcome`.
- [ ] Run tests and verify scene node tests still fail only for missing dialogue panel.
- [ ] Commit:

```powershell
git add scenes/world/World.gd
git commit -m "feat: add world task gate logic"
```

### Task 3: Dialogue Panel Scene UI

**Files:**
- Modify: `scenes/world/World.tscn`
- Modify: `scenes/world/World.gd`

- [ ] Add dialogue panel nodes to `World.tscn`.
- [ ] Add onready vars and `_show_dialogue()` / close handler in `World.gd`.
- [ ] Connect `DialogueCloseButton.pressed` to `_on_dialogue_close_button_pressed`.
- [ ] Run tests and verify GREEN.
- [ ] Run headless open check.
- [ ] Commit:

```powershell
git add scenes/world/World.tscn scenes/world/World.gd
git commit -m "feat: add world NPC dialogue panel"
```

### Task 4: Docs and Push

**Files:**
- Modify: `docs/spec/acceptance.md`

- [ ] Add V2-2 acceptance bullets.
- [ ] Run final tests and open check.
- [ ] Commit docs.
- [ ] Push:

```powershell
git push -u origin v2-world-npc-quest-slice
```
