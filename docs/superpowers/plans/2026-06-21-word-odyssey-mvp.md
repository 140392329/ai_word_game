# Word Odyssey MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a runnable Godot 4 vertical-slice MVP for Word Odyssey: character creation, beginner route selection, chapter 1 dialogue, vocabulary battle, result screen, and local save.

**Architecture:** Use a data-driven Godot 4 project with small GDScript modules for vocabulary loading, quiz generation, review scheduling, battle state, player state, and save management. Scenes are thin UI controllers that call these modules and route the player through the MVP flow.

**Tech Stack:** Godot 4.x, GDScript, JSON content files, `user://save_game.json`, Godot headless script tests.

---

## File Structure

Create these files and directories:

- `project.godot`: Godot project config with `MainMenu.tscn` as the main scene.
- `assets/audio/words/.gitkeep`: placeholder directory for future word audio files.
- `assets/effects/.gitkeep`: placeholder effects directory.
- `assets/images/.gitkeep`: placeholder images directory.
- `data/vocabulary/beginner.json`: beginner route sample vocabulary.
- `data/quests/chapter1_main_001.json`: first quest with learning goal and required words.
- `data/story/chapter1_intro.json`: first dialogue sequence.
- `scenes/ui/MainMenu.tscn`: title, character creation, continue button.
- `scenes/ui/MainMenu.gd`: main menu controller.
- `scenes/ui/RouteSelect.tscn`: route selection screen.
- `scenes/ui/RouteSelect.gd`: route selection controller.
- `scenes/dialogue/Dialogue.tscn`: story dialogue screen.
- `scenes/dialogue/Dialogue.gd`: dialogue controller.
- `scenes/battle/Battle.tscn`: Mist Monster battle screen.
- `scenes/battle/Battle.gd`: battle UI controller.
- `scenes/ui/Result.tscn`: battle result screen.
- `scenes/ui/Result.gd`: result/save controller.
- `scenes/ui/Home.tscn`: simple saved-progress home screen.
- `scenes/ui/Home.gd`: home controller.
- `scripts/app/game_state.gd`: shared in-memory session state.
- `scripts/battle/battle_state.gd`: battle rules and result summary.
- `scripts/learning/quiz_generator.gd`: multiple-choice question generation.
- `scripts/learning/review_scheduler.gd`: Ebbinghaus-style review scheduling.
- `scripts/learning/vocabulary_loader.gd`: JSON loading and validation.
- `scripts/player/player_state.gd`: player/save data shape and learning updates.
- `scripts/save/save_manager.gd`: local save read/write.
- `tests/test_runner.gd`: headless test runner for logic modules and data validation.

Each logic script should extend `RefCounted` and expose a small API so it can be tested without loading scenes. Scene scripts should keep UI code separate from learning and battle rules.

## Verification Command

Use this command whenever a task says to run tests:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

If the executable is named `godot4`, use:

```powershell
godot4 --headless --path . --script tests/test_runner.gd
```

Expected passing output ends with:

```text
ALL TESTS PASSED
```

If neither command exists, locate the Godot 4 executable and run the same arguments with its full path.

---

### Task 1: Project Skeleton and Test Runner

**Files:**
- Create: `project.godot`
- Create: `assets/audio/words/.gitkeep`
- Create: `assets/effects/.gitkeep`
- Create: `assets/images/.gitkeep`
- Create: `tests/test_runner.gd`

- [ ] **Step 1: Create the Godot project config**

Create `project.godot`:

```ini
; Engine configuration file.
; Best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section]
;   param=value

config_version=5

[application]

config/name="Word Odyssey"
run/main_scene="res://scenes/ui/MainMenu.tscn"
config/features=PackedStringArray("4.0")
config/icon="res://icon.svg"

[display]

window/size/viewport_width=1280
window/size/viewport_height=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
```

- [ ] **Step 2: Create placeholder asset directories**

Create empty `.gitkeep` files at:

```text
assets/audio/words/.gitkeep
assets/effects/.gitkeep
assets/images/.gitkeep
```

- [ ] **Step 3: Write the initial failing test runner**

Create `tests/test_runner.gd`:

```gdscript
extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	print("Running Word Odyssey tests")
	_test_vocabulary_loader_script_exists()
	_finish()

func _test_vocabulary_loader_script_exists() -> void:
	var exists := ResourceLoader.exists("res://scripts/learning/vocabulary_loader.gd")
	_assert_true(exists, "vocabulary_loader.gd should exist")

func _assert_true(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func _finish() -> void:
	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("TESTS FAILED: %d" % failures.size())
		for failure in failures:
			print("- %s" % failure)
		quit(1)
```

- [ ] **Step 4: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL with `vocabulary_loader.gd should exist`.

- [ ] **Step 5: Commit**

If the workspace is a git repository:

```powershell
git add project.godot assets tests/test_runner.gd
git commit -m "chore: scaffold Godot project and test runner"
```

If the workspace is still not a git repository, record the changed files in the final task notes instead of committing.

---

### Task 2: Vocabulary Loader and Beginner Data

**Files:**
- Create: `scripts/learning/vocabulary_loader.gd`
- Create: `data/vocabulary/beginner.json`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Replace the test runner with vocabulary data tests**

Update `tests/test_runner.gd`:

```gdscript
extends SceneTree

const VocabularyLoader := preload("res://scripts/learning/vocabulary_loader.gd")

var failures: Array[String] = []

func _initialize() -> void:
	print("Running Word Odyssey tests")
	_test_vocabulary_loader_loads_beginner_words()
	_test_vocabulary_loader_rejects_missing_examples()
	_finish()

func _test_vocabulary_loader_loads_beginner_words() -> void:
	var loader := VocabularyLoader.new()
	var result := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	_assert_true(result.ok, "beginner vocabulary should load")
	_assert_equal(result.route_id, "beginner", "route id should be beginner")
	_assert_true(result.words.size() >= 5, "beginner vocabulary should include at least 5 words")
	for word in result.words:
		_assert_true(word.has("id"), "word should have id")
		_assert_true(word.has("spelling"), "word should have spelling")
		_assert_true(word.has("phonetic"), "word should have phonetic")
		_assert_true(word.has("meaning_zh"), "word should have meaning_zh")
		_assert_true(word.has("example_en"), "word should have example_en")
		_assert_true(word.has("example_zh"), "word should have example_zh")
		_assert_true(word.has("audio"), "word should have audio")
		_assert_true(word.has("theme"), "word should have theme")
		_assert_true(word.has("difficulty"), "word should have difficulty")

func _test_vocabulary_loader_rejects_missing_examples() -> void:
	var loader := VocabularyLoader.new()
	var invalid := {
		"route_id": "bad",
		"route_name": "Bad Route",
		"exam_type": "Bad",
		"words": [
			{
				"id": "bad_001",
				"spelling": "bad",
				"phonetic": "/bad/",
				"meaning_zh": "坏的",
				"audio": "res://assets/audio/words/bad.ogg",
				"theme": "test",
				"difficulty": 1
			}
		]
	}
	var errors := loader.validate_vocabulary(invalid)
	_assert_true(errors.size() > 0, "missing example fields should produce validation errors")

func _assert_true(value: bool, message: String) -> void:
	if not value:
		failures.append(message)
		push_error(message)

func _assert_equal(actual, expected, message: String) -> void:
	if actual != expected:
		var full_message := "%s. Expected %s, got %s" % [message, str(expected), str(actual)]
		failures.append(full_message)
		push_error(full_message)

func _finish() -> void:
	if failures.is_empty():
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("TESTS FAILED: %d" % failures.size())
		for failure in failures:
			print("- %s" % failure)
		quit(1)
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `scripts/learning/vocabulary_loader.gd` and `data/vocabulary/beginner.json` do not exist.

- [ ] **Step 3: Create beginner vocabulary data**

Create `data/vocabulary/beginner.json`:

```json
{
  "route_id": "beginner",
  "route_name": "新手学院",
  "exam_type": "高中核心词",
  "words": [
    {
      "id": "beginner_memory_001",
      "spelling": "memory",
      "phonetic": "/ˈmeməri/",
      "meaning_zh": "记忆；回忆",
      "example_en": "The old book brought back a warm memory.",
      "example_zh": "那本旧书唤起了一段温暖的回忆。",
      "audio": "res://assets/audio/words/memory.ogg",
      "theme": "memory",
      "difficulty": 1
    },
    {
      "id": "beginner_memory_002",
      "spelling": "remember",
      "phonetic": "/rɪˈmembər/",
      "meaning_zh": "记得；想起",
      "example_en": "Please remember the word before the battle begins.",
      "example_zh": "请在战斗开始前记住这个单词。",
      "audio": "res://assets/audio/words/remember.ogg",
      "theme": "memory",
      "difficulty": 1
    },
    {
      "id": "beginner_memory_003",
      "spelling": "forget",
      "phonetic": "/fərˈɡet/",
      "meaning_zh": "忘记",
      "example_en": "Do not forget the village elder's request.",
      "example_zh": "不要忘记村长的请求。",
      "audio": "res://assets/audio/words/forget.ogg",
      "theme": "memory",
      "difficulty": 1
    },
    {
      "id": "beginner_memory_004",
      "spelling": "recall",
      "phonetic": "/rɪˈkɔːl/",
      "meaning_zh": "回想起；召回",
      "example_en": "The keeper tried to recall the lost words.",
      "example_zh": "守护者试着回想起失落的词语。",
      "audio": "res://assets/audio/words/recall.ogg",
      "theme": "memory",
      "difficulty": 2
    },
    {
      "id": "beginner_memory_005",
      "spelling": "knowledge",
      "phonetic": "/ˈnɑːlɪdʒ/",
      "meaning_zh": "知识",
      "example_en": "Knowledge gives power to every Word Keeper.",
      "example_zh": "知识给予每一位词语守护者力量。",
      "audio": "res://assets/audio/words/knowledge.ogg",
      "theme": "memory",
      "difficulty": 2
    }
  ]
}
```

- [ ] **Step 4: Create vocabulary loader**

Create `scripts/learning/vocabulary_loader.gd`:

```gdscript
extends RefCounted

const REQUIRED_WORD_FIELDS := [
	"id",
	"spelling",
	"phonetic",
	"meaning_zh",
	"example_en",
	"example_zh",
	"audio",
	"theme",
	"difficulty"
]

func load_vocabulary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "词库文件不存在: %s" % path, "route_id": "", "words": []}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "词库文件无法打开: %s" % path, "route_id": "", "words": []}

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "词库 JSON 格式错误: %s" % path, "route_id": "", "words": []}

	var errors := validate_vocabulary(parsed)
	if not errors.is_empty():
		return {"ok": false, "error": "\n".join(errors), "route_id": parsed.get("route_id", ""), "words": []}

	return {
		"ok": true,
		"error": "",
		"route_id": parsed["route_id"],
		"route_name": parsed["route_name"],
		"exam_type": parsed["exam_type"],
		"words": parsed["words"]
	}

func validate_vocabulary(data: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for field in ["route_id", "route_name", "exam_type", "words"]:
		if not data.has(field):
			errors.append("词库缺少字段: %s" % field)

	if not data.has("words") or typeof(data["words"]) != TYPE_ARRAY:
		errors.append("词库 words 必须是数组")
		return errors

	for index in data["words"].size():
		var word = data["words"][index]
		if typeof(word) != TYPE_DICTIONARY:
			errors.append("第 %d 个单词不是对象" % index)
			continue
		for field in REQUIRED_WORD_FIELDS:
			if not word.has(field):
				errors.append("单词 %s 缺少字段: %s" % [word.get("id", str(index)), field])
			elif str(word[field]).strip_edges().is_empty():
				errors.append("单词 %s 字段为空: %s" % [word.get("id", str(index)), field])

	return errors
```

- [ ] **Step 5: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 6: Commit**

If git is available:

```powershell
git add data/vocabulary/beginner.json scripts/learning/vocabulary_loader.gd tests/test_runner.gd
git commit -m "feat: add beginner vocabulary loader"
```

---

### Task 3: Quiz Generator

**Files:**
- Create: `scripts/learning/quiz_generator.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing quiz generator tests**

Add this preload near the top of `tests/test_runner.gd`:

```gdscript
const QuizGenerator := preload("res://scripts/learning/quiz_generator.gd")
```

Add these calls in `_initialize()` after the vocabulary tests:

```gdscript
	_test_quiz_generator_creates_unique_options()
	_test_quiz_generator_rejects_missing_word_id()
```

Add these test functions before `_assert_true`:

```gdscript
func _test_quiz_generator_creates_unique_options() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var generator := QuizGenerator.new()
	var question := generator.create_question(vocab.words, "beginner_memory_001")
	_assert_true(question.ok, "question should be generated")
	_assert_equal(question.word_id, "beginner_memory_001", "question word id should match")
	_assert_equal(question.correct_answer, "记忆；回忆", "correct answer should be word meaning")
	_assert_true(question.options.has("记忆；回忆"), "options should include correct answer")
	var unique := {}
	for option in question.options:
		unique[option] = true
	_assert_equal(unique.size(), question.options.size(), "options should be unique")

func _test_quiz_generator_rejects_missing_word_id() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var generator := QuizGenerator.new()
	var question := generator.create_question(vocab.words, "missing_word")
	_assert_true(not question.ok, "missing word id should fail question generation")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `scripts/learning/quiz_generator.gd` does not exist.

- [ ] **Step 3: Create quiz generator**

Create `scripts/learning/quiz_generator.gd`:

```gdscript
extends RefCounted

func create_question(words: Array, word_id: String) -> Dictionary:
	var target := _find_word(words, word_id)
	if target.is_empty():
		return {"ok": false, "error": "找不到单词: %s" % word_id}

	var options: Array[String] = [target["meaning_zh"]]
	for word in words:
		if typeof(word) != TYPE_DICTIONARY:
			continue
		var meaning := str(word.get("meaning_zh", ""))
		if word.get("id", "") != word_id and not meaning.is_empty() and not options.has(meaning):
			options.append(meaning)
		if options.size() >= 4:
			break

	return {
		"ok": true,
		"error": "",
		"word_id": target["id"],
		"spelling": target["spelling"],
		"phonetic": target["phonetic"],
		"example_en": target["example_en"],
		"example_zh": target["example_zh"],
		"correct_answer": target["meaning_zh"],
		"options": options
	}

func _find_word(words: Array, word_id: String) -> Dictionary:
	for word in words:
		if typeof(word) == TYPE_DICTIONARY and word.get("id", "") == word_id:
			return word
	return {}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 5: Commit**

If git is available:

```powershell
git add scripts/learning/quiz_generator.gd tests/test_runner.gd
git commit -m "feat: add vocabulary quiz generator"
```

---

### Task 4: Review Scheduler and Player State

**Files:**
- Create: `scripts/learning/review_scheduler.gd`
- Create: `scripts/player/player_state.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing review and player state tests**

Add these preloads:

```gdscript
const ReviewScheduler := preload("res://scripts/learning/review_scheduler.gd")
const PlayerState := preload("res://scripts/player/player_state.gd")
```

Add these calls in `_initialize()`:

```gdscript
	_test_review_scheduler_advances_intervals()
	_test_player_state_updates_correct_and_wrong_answers()
```

Add these test functions:

```gdscript
func _test_review_scheduler_advances_intervals() -> void:
	var scheduler := ReviewScheduler.new()
	_assert_equal(scheduler.next_stage(0, true), 1, "new correct answer should move to stage 1")
	_assert_equal(scheduler.next_stage(1, true), 2, "stage 1 correct answer should move to stage 2")
	_assert_equal(scheduler.next_stage(5, true), 5, "max stage should remain capped")
	_assert_equal(scheduler.next_stage(3, false), 1, "wrong answer should reset to stage 1")
	_assert_equal(scheduler.days_for_stage(1), 1, "stage 1 should be 1 day")
	_assert_equal(scheduler.days_for_stage(5), 30, "stage 5 should be 30 days")

func _test_player_state_updates_correct_and_wrong_answers() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	player.record_answer("beginner_memory_001", true, "2026-06-21")
	player.record_answer("beginner_memory_002", false, "2026-06-21")
	var data := player.to_save_data()
	_assert_equal(data.player.name, "林安", "player name should persist")
	_assert_equal(data.player.route_id, "beginner", "route should persist")
	_assert_equal(data.learning.word_records.beginner_memory_001.correct_count, 1, "correct count should update")
	_assert_equal(data.learning.word_records.beginner_memory_002.wrong_count, 1, "wrong count should update")
	_assert_true(data.learning.mistake_word_ids.has("beginner_memory_002"), "wrong word should enter mistake book")
	_assert_equal(data.learning.word_records.beginner_memory_001.next_review_at, "2026-06-22", "correct word should schedule next review")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `review_scheduler.gd` and `player_state.gd` do not exist.

- [ ] **Step 3: Create review scheduler**

Create `scripts/learning/review_scheduler.gd`:

```gdscript
extends RefCounted

const INTERVAL_DAYS := [1, 3, 7, 15, 30]

func next_stage(current_stage: int, answered_correctly: bool) -> int:
	if not answered_correctly:
		return 1
	return clampi(current_stage + 1, 1, INTERVAL_DAYS.size())

func days_for_stage(stage: int) -> int:
	var index := clampi(stage, 1, INTERVAL_DAYS.size()) - 1
	return INTERVAL_DAYS[index]

func next_review_date(current_date: String, stage: int) -> String:
	var parts := current_date.split("-")
	var date := Time.get_datetime_dict_from_unix_time(Time.get_unix_time_from_datetime_string("%s-%s-%sT00:00:00" % [parts[0], parts[1], parts[2]]))
	var unix := Time.get_unix_time_from_datetime_dict(date)
	unix += days_for_stage(stage) * 24 * 60 * 60
	var next := Time.get_datetime_dict_from_unix_time(unix)
	return "%04d-%02d-%02d" % [next.year, next.month, next.day]
```

- [ ] **Step 4: Create player state**

Create `scripts/player/player_state.gd`:

```gdscript
extends RefCounted

const ReviewScheduler := preload("res://scripts/learning/review_scheduler.gd")

var data: Dictionary = {}
var scheduler := ReviewScheduler.new()

func create_new(player_name: String, route_id: String) -> void:
	data = {
		"player": {
			"name": player_name,
			"route_id": route_id,
			"level": 1,
			"experience": 0
		},
		"progress": {
			"chapter": 1,
			"current_quest_id": "chapter1_main_001",
			"completed_quests": []
		},
		"learning": {
			"word_records": {},
			"mistake_word_ids": [],
			"favorite_word_ids": []
		}
	}

func load_from_save(save_data: Dictionary) -> void:
	data = save_data.duplicate(true)

func record_answer(word_id: String, answered_correctly: bool, current_date: String) -> void:
	var records: Dictionary = data["learning"]["word_records"]
	if not records.has(word_id):
		records[word_id] = {
			"correct_count": 0,
			"wrong_count": 0,
			"review_stage": 0,
			"next_review_at": ""
		}

	var record: Dictionary = records[word_id]
	if answered_correctly:
		record["correct_count"] += 1
		data["player"]["experience"] += 10
	else:
		record["wrong_count"] += 1
		var mistakes: Array = data["learning"]["mistake_word_ids"]
		if not mistakes.has(word_id):
			mistakes.append(word_id)

	var next_stage_value := scheduler.next_stage(int(record["review_stage"]), answered_correctly)
	record["review_stage"] = next_stage_value
	record["next_review_at"] = scheduler.next_review_date(current_date, next_stage_value)

func complete_current_quest() -> void:
	var quest_id: String = data["progress"]["current_quest_id"]
	var completed: Array = data["progress"]["completed_quests"]
	if not completed.has(quest_id):
		completed.append(quest_id)

func to_save_data() -> Dictionary:
	return data.duplicate(true)
```

- [ ] **Step 5: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 6: Commit**

If git is available:

```powershell
git add scripts/learning/review_scheduler.gd scripts/player/player_state.gd tests/test_runner.gd
git commit -m "feat: add review scheduling and player state"
```

---

### Task 5: Save Manager

**Files:**
- Create: `scripts/save/save_manager.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing save manager test**

Add this preload:

```gdscript
const SaveManager := preload("res://scripts/save/save_manager.gd")
```

Add this call in `_initialize()`:

```gdscript
	_test_save_manager_round_trips_save_data()
```

Add this test function:

```gdscript
func _test_save_manager_round_trips_save_data() -> void:
	var save_manager := SaveManager.new()
	var test_path := "user://test_save_game.json"
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	player.record_answer("beginner_memory_001", true, "2026-06-21")
	var saved_ok := save_manager.save_to_path(player.to_save_data(), test_path)
	_assert_true(saved_ok, "save_to_path should return true")
	var loaded := save_manager.load_from_path(test_path)
	_assert_true(loaded.ok, "load_from_path should return ok")
	_assert_equal(loaded.data.player.name, "林安", "loaded player name should match")
	_assert_equal(loaded.data.learning.word_records.beginner_memory_001.correct_count, 1, "loaded correct count should match")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `scripts/save/save_manager.gd` does not exist.

- [ ] **Step 3: Create save manager**

Create `scripts/save/save_manager.gd`:

```gdscript
extends RefCounted

const DEFAULT_SAVE_PATH := "user://save_game.json"

func has_save() -> bool:
	return FileAccess.file_exists(DEFAULT_SAVE_PATH)

func save_game(save_data: Dictionary) -> bool:
	return save_to_path(save_data, DEFAULT_SAVE_PATH)

func load_game() -> Dictionary:
	return load_from_path(DEFAULT_SAVE_PATH)

func save_to_path(save_data: Dictionary, path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(save_data, "\t", false))
	return true

func load_from_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "存档不存在", "data": {}}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "存档无法打开", "data": {}}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档格式错误", "data": {}}
	return {"ok": true, "error": "", "data": parsed}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 5: Commit**

If git is available:

```powershell
git add scripts/save/save_manager.gd tests/test_runner.gd
git commit -m "feat: add local save manager"
```

---

### Task 6: Battle State

**Files:**
- Create: `scripts/battle/battle_state.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing battle state test**

Add this preload:

```gdscript
const BattleState := preload("res://scripts/battle/battle_state.gd")
```

Add this call in `_initialize()`:

```gdscript
	_test_battle_state_applies_correct_and_wrong_answers()
```

Add this test function:

```gdscript
func _test_battle_state_applies_correct_and_wrong_answers() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var battle := BattleState.new()
	battle.start(vocab.words, ["beginner_memory_001", "beginner_memory_002"], player)
	var first_question := battle.current_question()
	var correct_result := battle.answer(first_question.correct_answer, "2026-06-21")
	_assert_true(correct_result.correct, "answering correct option should be correct")
	_assert_equal(correct_result.damage, 10, "correct answer should deal 10 damage")
	var second_question := battle.current_question()
	var wrong_result := battle.answer("__wrong__", "2026-06-21")
	_assert_true(not wrong_result.correct, "wrong option should fail")
	_assert_equal(wrong_result.damage, 0, "wrong answer should deal 0 damage")
	var summary := battle.summary()
	_assert_equal(summary.correct_count, 1, "summary should count correct answers")
	_assert_equal(summary.wrong_count, 1, "summary should count wrong answers")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `scripts/battle/battle_state.gd` does not exist.

- [ ] **Step 3: Create battle state**

Create `scripts/battle/battle_state.gd`:

```gdscript
extends RefCounted

const QuizGenerator := preload("res://scripts/learning/quiz_generator.gd")

const PLAYER_MAX_HP := 30
const BOSS_MAX_HP := 25
const CORRECT_DAMAGE := 10
const WRONG_DAMAGE := 0

var words: Array = []
var required_word_ids: Array[String] = []
var player_state
var generator := QuizGenerator.new()
var player_hp := PLAYER_MAX_HP
var boss_hp := BOSS_MAX_HP
var current_index := 0
var practiced_word_ids: Array[String] = []
var correct_count := 0
var wrong_count := 0
var last_question: Dictionary = {}

func start(all_words: Array, quest_word_ids: Array, player) -> void:
	words = all_words
	required_word_ids.clear()
	for word_id in quest_word_ids:
		required_word_ids.append(str(word_id))
	player_state = player
	player_hp = PLAYER_MAX_HP
	boss_hp = BOSS_MAX_HP
	current_index = 0
	practiced_word_ids.clear()
	correct_count = 0
	wrong_count = 0
	last_question = {}

func current_question() -> Dictionary:
	if required_word_ids.is_empty():
		return {"ok": false, "error": "任务没有绑定单词"}
	var word_id := required_word_ids[current_index % required_word_ids.size()]
	last_question = generator.create_question(words, word_id)
	return last_question

func answer(selected_answer: String, current_date: String) -> Dictionary:
	if last_question.is_empty():
		current_question()
	var is_correct := selected_answer == last_question.get("correct_answer", "")
	var damage := CORRECT_DAMAGE if is_correct else WRONG_DAMAGE
	boss_hp = maxi(0, boss_hp - damage)
	if is_correct:
		correct_count += 1
	else:
		wrong_count += 1
	var word_id := str(last_question.get("word_id", ""))
	if not word_id.is_empty():
		practiced_word_ids.append(word_id)
		player_state.record_answer(word_id, is_correct, current_date)
	current_index += 1
	last_question = {}
	return {
		"correct": is_correct,
		"damage": damage,
		"boss_hp": boss_hp,
		"battle_finished": boss_hp <= 0
	}

func summary() -> Dictionary:
	var total := correct_count + wrong_count
	var accuracy := 0.0
	if total > 0:
		accuracy = float(correct_count) / float(total)
	return {
		"victory": boss_hp <= 0,
		"practiced_word_ids": practiced_word_ids,
		"correct_count": correct_count,
		"wrong_count": wrong_count,
		"accuracy": accuracy,
		"player_hp": player_hp,
		"boss_hp": boss_hp
	}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 5: Commit**

If git is available:

```powershell
git add scripts/battle/battle_state.gd tests/test_runner.gd
git commit -m "feat: add vocabulary battle state"
```

---

### Task 7: Quest and Story Data

**Files:**
- Create: `data/quests/chapter1_main_001.json`
- Create: `data/story/chapter1_intro.json`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing quest and story tests**

Add this call in `_initialize()`:

```gdscript
	_test_chapter1_quest_and_story_data()
```

Add these helpers and test function:

```gdscript
func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

func _test_chapter1_quest_and_story_data() -> void:
	var quest := _load_json("res://data/quests/chapter1_main_001.json")
	_assert_equal(quest.get("id", ""), "chapter1_main_001", "quest id should match")
	_assert_true(str(quest.get("learning_goal", "")).length() > 0, "quest should include learning goal")
	_assert_true(quest.get("required_word_ids", []).size() >= 5, "quest should require at least 5 words")
	_assert_equal(quest.get("battle_id", ""), "battle_mist_monster", "quest should start Mist Monster battle")
	var story := _load_json("res://data/story/chapter1_intro.json")
	_assert_equal(story.get("chapter_id", ""), "chapter1", "story chapter should match")
	_assert_true(story.get("dialogue", []).size() >= 3, "story should include at least 3 dialogue lines")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because quest and story JSON files do not exist.

- [ ] **Step 3: Create quest data**

Create `data/quests/chapter1_main_001.json`:

```json
{
  "id": "chapter1_main_001",
  "title": "找回村长的记忆",
  "chapter": 1,
  "learning_goal": "掌握 memory/remember/forget/recall/knowledge 等记忆主题词",
  "required_word_ids": [
    "beginner_memory_001",
    "beginner_memory_002",
    "beginner_memory_003",
    "beginner_memory_004",
    "beginner_memory_005"
  ],
  "battle_id": "battle_mist_monster",
  "boss_name": "Mist Monster"
}
```

- [ ] **Step 4: Create story data**

Create `data/story/chapter1_intro.json`:

```json
{
  "chapter_id": "chapter1",
  "title": "失落的新手村",
  "quest_id": "chapter1_main_001",
  "dialogue": [
    {
      "speaker": "村长",
      "text": "年轻的词语守护者，村子的记忆正在被迷雾吞噬。"
    },
    {
      "speaker": "村长",
      "text": "请找回 memory、remember、forget、recall 和 knowledge 这些词语碎片。"
    },
    {
      "speaker": "系统",
      "text": "学习目标：掌握记忆主题词，并用它们击败 Mist Monster。"
    }
  ],
  "next_scene": "res://scenes/battle/Battle.tscn"
}
```

- [ ] **Step 5: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 6: Commit**

If git is available:

```powershell
git add data/quests/chapter1_main_001.json data/story/chapter1_intro.json tests/test_runner.gd
git commit -m "feat: add chapter one quest and story data"
```

---

### Task 8: Shared Game State

**Files:**
- Create: `scripts/app/game_state.gd`
- Modify: `tests/test_runner.gd`

- [ ] **Step 1: Add failing game state test**

Add this preload:

```gdscript
const GameState := preload("res://scripts/app/game_state.gd")
```

Add this call in `_initialize()`:

```gdscript
	_test_game_state_starts_new_game()
```

Add this test function:

```gdscript
func _test_game_state_starts_new_game() -> void:
	var game_state := GameState.new()
	game_state.start_new_game("林安", "beginner")
	_assert_equal(game_state.player.to_save_data().player.name, "林安", "game state should create player")
	_assert_equal(game_state.selected_route_id, "beginner", "game state should store selected route")
	_assert_equal(game_state.current_quest_path, "res://data/quests/chapter1_main_001.json", "game state should set first quest")
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: FAIL because `scripts/app/game_state.gd` does not exist.

- [ ] **Step 3: Create game state**

Create `scripts/app/game_state.gd`:

```gdscript
extends RefCounted

const PlayerState := preload("res://scripts/player/player_state.gd")

var player := PlayerState.new()
var selected_route_id := ""
var current_quest_path := "res://data/quests/chapter1_main_001.json"
var battle_summary: Dictionary = {}

func start_new_game(player_name: String, route_id: String) -> void:
	selected_route_id = route_id
	player.create_new(player_name, route_id)
	current_quest_path = "res://data/quests/chapter1_main_001.json"
	battle_summary = {}

func load_from_save(save_data: Dictionary) -> void:
	player.load_from_save(save_data)
	selected_route_id = str(save_data.get("player", {}).get("route_id", "beginner"))
	current_quest_path = "res://data/quests/%s.json" % str(save_data.get("progress", {}).get("current_quest_id", "chapter1_main_001"))
	battle_summary = {}
```

- [ ] **Step 4: Run test to verify it passes**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 5: Commit**

If git is available:

```powershell
git add scripts/app/game_state.gd tests/test_runner.gd
git commit -m "feat: add shared game state"
```

---

### Task 9: Main Menu and Route Selection Scenes

**Files:**
- Create: `scenes/ui/MainMenu.tscn`
- Create: `scenes/ui/MainMenu.gd`
- Create: `scenes/ui/RouteSelect.tscn`
- Create: `scenes/ui/RouteSelect.gd`

- [ ] **Step 1: Create MainMenu controller**

Create `scenes/ui/MainMenu.gd`:

```gdscript
extends Control

const SaveManager := preload("res://scripts/save/save_manager.gd")
const GameState := preload("res://scripts/app/game_state.gd")

var save_manager := SaveManager.new()
var game_state := GameState.new()

@onready var name_input: LineEdit = %NameInput
@onready var continue_button: Button = %ContinueButton
@onready var message_label: Label = %MessageLabel

func _ready() -> void:
	continue_button.disabled = not save_manager.has_save()
	message_label.text = "输入名字，成为词语守护者。"

func _on_start_button_pressed() -> void:
	var player_name := name_input.text.strip_edges()
	if player_name.is_empty():
		message_label.text = "请输入角色名字。"
		return
	game_state.start_new_game(player_name, "beginner")
	get_tree().set_meta("game_state", game_state)
	get_tree().change_scene_to_file("res://scenes/ui/RouteSelect.tscn")

func _on_continue_button_pressed() -> void:
	var loaded := save_manager.load_game()
	if not loaded.ok:
		message_label.text = "存档读取失败，可以重新开始。"
		return
	game_state.load_from_save(loaded.data)
	get_tree().set_meta("game_state", game_state)
	get_tree().change_scene_to_file("res://scenes/ui/Home.tscn")
```

- [ ] **Step 2: Create MainMenu scene**

Create `scenes/ui/MainMenu.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_main_menu"]

[ext_resource type="Script" path="res://scenes/ui/MainMenu.gd" id="1"]

[node name="MainMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -260.0
offset_top = -190.0
offset_right = 260.0
offset_bottom = 190.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 18

[node name="Title" type="Label" parent="Panel/VBox"]
layout_mode = 2
text = "Word Odyssey 单词奇旅"
horizontal_alignment = 1

[node name="NameInput" type="LineEdit" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
placeholder_text = "输入守护者名字"

[node name="StartButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "开始旅程"

[node name="ContinueButton" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "继续游戏"

[node name="MessageLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[connection signal="pressed" from="Panel/VBox/StartButton" to="." method="_on_start_button_pressed"]
[connection signal="pressed" from="Panel/VBox/ContinueButton" to="." method="_on_continue_button_pressed"]
```

- [ ] **Step 3: Create RouteSelect controller**

Create `scenes/ui/RouteSelect.gd`:

```gdscript
extends Control

@onready var message_label: Label = %MessageLabel

func _ready() -> void:
	message_label.text = "MVP 当前开放：新手学院。其他路线将在后续版本开放。"

func _on_beginner_button_pressed() -> void:
	var game_state = get_tree().get_meta("game_state")
	if game_state == null:
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	game_state.selected_route_id = "beginner"
	get_tree().change_scene_to_file("res://scenes/dialogue/Dialogue.tscn")
```

- [ ] **Step 4: Create RouteSelect scene**

Create `scenes/ui/RouteSelect.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_route_select"]

[ext_resource type="Script" path="res://scenes/ui/RouteSelect.gd" id="1"]

[node name="RouteSelect" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -360.0
offset_top = -230.0
offset_right = 360.0
offset_bottom = 230.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 14

[node name="Title" type="Label" parent="Panel/VBox"]
layout_mode = 2
text = "选择学习路线"
horizontal_alignment = 1

[node name="BeginnerButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "新手学院 - 高中核心词"

[node name="Cet4Button" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "CET4 四级大陆（未开放）"
disabled = true

[node name="Cet6Button" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "CET6 六级王国（未开放）"
disabled = true

[node name="PostgradButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "考研英语 研究院高塔（未开放）"
disabled = true

[node name="IeltsButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "IELTS 国际港口（未开放）"
disabled = true

[node name="ToeflButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "TOEFL 世界议会（未开放）"
disabled = true

[node name="MessageLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[connection signal="pressed" from="Panel/VBox/BeginnerButton" to="." method="_on_beginner_button_pressed"]
```

- [ ] **Step 5: Run logic tests**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 6: Open the project and verify manually**

Run:

```powershell
godot --path .
```

Expected: project opens to `Word Odyssey 单词奇旅`; entering a name and pressing `开始旅程` opens route selection.

- [ ] **Step 7: Commit**

If git is available:

```powershell
git add scenes/ui/MainMenu.* scenes/ui/RouteSelect.*
git commit -m "feat: add menu and route selection scenes"
```

---

### Task 10: Dialogue, Battle, Result, and Home Scenes

**Files:**
- Create: `scenes/dialogue/Dialogue.tscn`
- Create: `scenes/dialogue/Dialogue.gd`
- Create: `scenes/battle/Battle.tscn`
- Create: `scenes/battle/Battle.gd`
- Create: `scenes/ui/Result.tscn`
- Create: `scenes/ui/Result.gd`
- Create: `scenes/ui/Home.tscn`
- Create: `scenes/ui/Home.gd`

- [ ] **Step 1: Create Dialogue controller**

Create `scenes/dialogue/Dialogue.gd`:

```gdscript
extends Control

var story: Dictionary = {}
var index := 0

@onready var title_label: Label = %TitleLabel
@onready var speaker_label: Label = %SpeakerLabel
@onready var text_label: Label = %TextLabel
@onready var next_button: Button = %NextButton

func _ready() -> void:
	story = _load_json("res://data/story/chapter1_intro.json")
	title_label.text = story.get("title", "失落的新手村")
	_show_line()

func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _show_line() -> void:
	var dialogue: Array = story.get("dialogue", [])
	if index >= dialogue.size():
		get_tree().change_scene_to_file("res://scenes/battle/Battle.tscn")
		return
	var line: Dictionary = dialogue[index]
	speaker_label.text = line.get("speaker", "")
	text_label.text = line.get("text", "")
	next_button.text = "进入战斗" if index == dialogue.size() - 1 else "继续"

func _on_next_button_pressed() -> void:
	index += 1
	_show_line()
```

- [ ] **Step 2: Create Dialogue scene**

Create `scenes/dialogue/Dialogue.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_dialogue"]

[ext_resource type="Script" path="res://scenes/dialogue/Dialogue.gd" id="1"]

[node name="Dialogue" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -420.0
offset_top = -220.0
offset_right = 420.0
offset_bottom = 220.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 18

[node name="TitleLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "失落的新手村"
horizontal_alignment = 1

[node name="SpeakerLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""

[node name="TextLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
autowrap_mode = 3

[node name="NextButton" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "继续"

[connection signal="pressed" from="Panel/VBox/NextButton" to="." method="_on_next_button_pressed"]
```

- [ ] **Step 3: Create Battle controller**

Create `scenes/battle/Battle.gd`:

```gdscript
extends Control

const VocabularyLoader := preload("res://scripts/learning/vocabulary_loader.gd")
const BattleState := preload("res://scripts/battle/battle_state.gd")

var battle := BattleState.new()
var current_question: Dictionary = {}

@onready var hp_label: Label = %HpLabel
@onready var word_label: Label = %WordLabel
@onready var phonetic_label: Label = %PhoneticLabel
@onready var example_label: Label = %ExampleLabel
@onready var feedback_label: Label = %FeedbackLabel
@onready var option_buttons := [%OptionA, %OptionB, %OptionC, %OptionD]

func _ready() -> void:
	var game_state = get_tree().get_meta("game_state")
	if game_state == null:
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var quest := _load_json("res://data/quests/chapter1_main_001.json")
	battle.start(vocab.words, quest.required_word_ids, game_state.player)
	_show_question()

func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _show_question() -> void:
	current_question = battle.current_question()
	hp_label.text = "Word Keeper HP %d / Mist Monster HP %d" % [battle.player_hp, battle.boss_hp]
	word_label.text = "Fireball: %s 的正确释义是？" % current_question.spelling
	phonetic_label.text = current_question.phonetic
	example_label.text = "%s\n%s" % [current_question.example_en, current_question.example_zh]
	for i in option_buttons.size():
		var button: Button = option_buttons[i]
		if i < current_question.options.size():
			button.text = current_question.options[i]
			button.visible = true
			button.disabled = false
		else:
			button.visible = false

func _answer(index: int) -> void:
	var selected := str(option_buttons[index].text)
	var result := battle.answer(selected, Time.get_date_string_from_system())
	feedback_label.text = "回答正确，Fireball 命中！" if result.correct else "回答错误，技能失败。"
	if result.battle_finished:
		var game_state = get_tree().get_meta("game_state")
		game_state.battle_summary = battle.summary()
		game_state.player.complete_current_quest()
		get_tree().change_scene_to_file("res://scenes/ui/Result.tscn")
	else:
		_show_question()

func _on_option_a_pressed() -> void:
	_answer(0)

func _on_option_b_pressed() -> void:
	_answer(1)

func _on_option_c_pressed() -> void:
	_answer(2)

func _on_option_d_pressed() -> void:
	_answer(3)
```

- [ ] **Step 4: Create Battle scene**

Create `scenes/battle/Battle.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_battle"]

[ext_resource type="Script" path="res://scenes/battle/Battle.gd" id="1"]

[node name="Battle" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -470.0
offset_top = -300.0
offset_right = 470.0
offset_bottom = 300.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 12

[node name="HpLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""

[node name="WordLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[node name="PhoneticLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[node name="ExampleLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
autowrap_mode = 3

[node name="OptionA" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "A"

[node name="OptionB" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "B"

[node name="OptionC" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "C"

[node name="OptionD" type="Button" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = "D"

[node name="FeedbackLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[connection signal="pressed" from="Panel/VBox/OptionA" to="." method="_on_option_a_pressed"]
[connection signal="pressed" from="Panel/VBox/OptionB" to="." method="_on_option_b_pressed"]
[connection signal="pressed" from="Panel/VBox/OptionC" to="." method="_on_option_c_pressed"]
[connection signal="pressed" from="Panel/VBox/OptionD" to="." method="_on_option_d_pressed"]
```

- [ ] **Step 5: Create Result controller**

Create `scenes/ui/Result.gd`:

```gdscript
extends Control

const SaveManager := preload("res://scripts/save/save_manager.gd")

@onready var summary_label: Label = %SummaryLabel

func _ready() -> void:
	var game_state = get_tree().get_meta("game_state")
	if game_state == null:
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var summary: Dictionary = game_state.battle_summary
	var accuracy_percent := int(round(float(summary.get("accuracy", 0.0)) * 100.0))
	summary_label.text = "战斗胜利！\n练习单词：%d\n正确：%d\n错误：%d\n正确率：%d%%\n经验：%d" % [
		summary.get("practiced_word_ids", []).size(),
		summary.get("correct_count", 0),
		summary.get("wrong_count", 0),
		accuracy_percent,
		game_state.player.to_save_data().player.experience
	]
	var save_manager := SaveManager.new()
	save_manager.save_game(game_state.player.to_save_data())

func _on_home_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/Home.tscn")
```

- [ ] **Step 6: Create Result scene**

Create `scenes/ui/Result.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_result"]

[ext_resource type="Script" path="res://scenes/ui/Result.gd" id="1"]

[node name="Result" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -330.0
offset_top = -230.0
offset_right = 330.0
offset_bottom = 230.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 18

[node name="Title" type="Label" parent="Panel/VBox"]
layout_mode = 2
text = "战斗结算"
horizontal_alignment = 1

[node name="SummaryLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[node name="HomeButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "回到主界面"

[connection signal="pressed" from="Panel/VBox/HomeButton" to="." method="_on_home_button_pressed"]
```

- [ ] **Step 7: Create Home controller**

Create `scenes/ui/Home.gd`:

```gdscript
extends Control

@onready var status_label: Label = %StatusLabel

func _ready() -> void:
	var game_state = get_tree().get_meta("game_state")
	if game_state == null:
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var data: Dictionary = game_state.player.to_save_data()
	status_label.text = "守护者：%s\n路线：%s\n等级：Lv%d\n经验：%d\n当前任务：%s\n已学习：%d\n错题：%d" % [
		data.player.name,
		data.player.route_id,
		data.player.level,
		data.player.experience,
		data.progress.current_quest_id,
		data.learning.word_records.size(),
		data.learning.mistake_word_ids.size()
	]

func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/dialogue/Dialogue.tscn")
```

- [ ] **Step 8: Create Home scene**

Create `scenes/ui/Home.tscn`:

```ini
[gd_scene load_steps=2 format=3 uid="uid://word_odyssey_home"]

[ext_resource type="Script" path="res://scenes/ui/Home.gd" id="1"]

[node name="Home" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Panel" type="PanelContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -330.0
offset_top = -230.0
offset_right = 330.0
offset_bottom = 230.0
grow_horizontal = 2
grow_vertical = 2

[node name="VBox" type="VBoxContainer" parent="Panel"]
layout_mode = 2
theme_override_constants/separation = 18

[node name="Title" type="Label" parent="Panel/VBox"]
layout_mode = 2
text = "词语守护者档案"
horizontal_alignment = 1

[node name="StatusLabel" type="Label" parent="Panel/VBox"]
unique_name_in_owner = true
layout_mode = 2
text = ""
horizontal_alignment = 1

[node name="ContinueButton" type="Button" parent="Panel/VBox"]
layout_mode = 2
text = "继续任务"

[connection signal="pressed" from="Panel/VBox/ContinueButton" to="." method="_on_continue_button_pressed"]
```

- [ ] **Step 9: Run logic tests**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 10: Manually run the vertical slice**

Run:

```powershell
godot --path .
```

Expected:

1. Main menu opens.
2. Enter a character name.
3. Select `新手学院`.
4. Read three dialogue lines.
5. Answer battle questions until Mist Monster HP reaches 0.
6. Result screen appears and saves progress.
7. Home screen shows learned words, route, level, and experience.

- [ ] **Step 11: Commit**

If git is available:

```powershell
git add scenes/dialogue scenes/battle scenes/ui/Result.* scenes/ui/Home.*
git commit -m "feat: add playable chapter one vertical slice"
```

---

### Task 11: Final Verification and Documentation

**Files:**
- Create: `docs/spec/acceptance.md`
- Modify: `docs/superpowers/plans/2026-06-21-word-odyssey-mvp.md` if execution notes are needed

- [ ] **Step 1: Create acceptance document**

Create `docs/spec/acceptance.md`:

```markdown
# Word Odyssey MVP Acceptance

## Functional Acceptance

- Player can create a character.
- Player can choose `新手学院`.
- Locked route cards are visible for CET4, CET6, 考研英语, IELTS, and TOEFL.
- Vocabulary loads from `data/vocabulary/beginner.json`.
- Every vocabulary word includes spelling, phonetic, Chinese meaning, English example, Chinese example, audio path, theme, and difficulty.
- Chapter 1 quest includes a learning goal.
- Mist Monster battle asks vocabulary questions.
- Correct answers damage the boss and add experience.
- Wrong answers enter the mistake book.
- Review dates are calculated with 1, 3, 7, 15, and 30 day stages.
- Local save writes to `user://save_game.json`.
- Continue game reads the saved player state.

## Verification Evidence

Record the final command output for:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Record the manual demo result:

```text
New game -> character creation -> 新手学院 -> chapter dialogue -> Mist Monster battle -> result -> save -> home
```
```

- [ ] **Step 2: Run all automated tests**

Run:

```powershell
godot --headless --path . --script tests/test_runner.gd
```

Expected: PASS with `ALL TESTS PASSED`.

- [ ] **Step 3: Run manual demo**

Run:

```powershell
godot --path .
```

Expected: the full MVP flow completes from new game to saved home screen.

- [ ] **Step 4: Check changed files**

Run:

```powershell
git status --short
```

Expected if git is initialized: only intended project, data, scene, script, test, and doc files are changed.

If this workspace is not a git repository, use:

```powershell
Get-ChildItem -Recurse -File | Select-Object FullName
```

Expected: created files match this plan.

- [ ] **Step 5: Final commit**

If git is available:

```powershell
git add .
git commit -m "docs: add MVP acceptance checklist"
```

If git is not available, report that commits were skipped because the workspace is not a git repository.

