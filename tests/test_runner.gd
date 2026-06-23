extends SceneTree

const VocabularyLoader := preload("res://scripts/learning/vocabulary_loader.gd")
const QuizGenerator := preload("res://scripts/learning/quiz_generator.gd")
const ReviewScheduler := preload("res://scripts/learning/review_scheduler.gd")
const PlayerState := preload("res://scripts/player/player_state.gd")
const SaveManager := preload("res://scripts/save/save_manager.gd")
const BattleState := preload("res://scripts/battle/battle_state.gd")
const GameState := preload("res://scripts/app/game_state.gd")

var failures: Array[String] = []

func _initialize() -> void:
	print("Running Word Odyssey tests")
	_test_vocabulary_loader_loads_beginner_words()
	_test_vocabulary_loader_rejects_missing_examples()
	_test_quiz_generator_creates_unique_options()
	_test_quiz_generator_rejects_missing_word_id()
	_test_quiz_generator_allows_fewer_unique_options()
	_test_review_scheduler_advances_intervals()
	_test_player_state_updates_correct_and_wrong_answers()
	_test_save_manager_round_trips_save_data()
	_test_save_manager_returns_error_for_missing_file()
	_test_save_manager_returns_error_for_invalid_json()
	_test_battle_state_applies_correct_and_wrong_answers()
	_test_battle_state_reaches_victory_after_enough_correct_answers()
	_test_battle_state_rejects_invalid_questions()
	_test_battle_state_rejects_missing_player_state()
	_test_battle_state_reuses_current_question_until_answered()
	_test_chapter1_quest_and_story_data()
	_test_game_state_starts_new_game()
	_test_game_state_loads_from_save()
	_test_game_state_load_from_save_resets_battle_summary()
	_test_game_state_load_from_save_defaults_missing_route()
	_test_game_state_load_from_save_defaults_null_route()
	_test_game_state_load_from_save_derives_current_quest_path()
	_test_game_state_load_from_save_defaults_blank_quest()
	_test_game_state_load_from_save_defaults_null_quest()
	_test_mvp_scenes_exist_and_load()
	_test_pixel_visual_components_exist_and_load()
	_test_mvp_scenes_include_pixel_backgrounds()
	_test_world_scene_exists_and_loads()
	_test_world_interaction_logic()
	_test_world_input_actions_exist()
	_test_route_select_enters_world_scene()
	_test_home_continue_enters_world_scene()
	_test_world_scene_includes_quest_panel()
	_test_world_formats_quest_status()
	_test_world_scene_includes_dialogue_panel()
	_test_world_task_gate_outcomes()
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

func _test_quiz_generator_creates_unique_options() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var generator := QuizGenerator.new()
	var question := generator.create_question(vocab.words, "beginner_memory_001")
	_assert_true(question.ok, "question should be generated")
	_assert_equal(question.word_id, "beginner_memory_001", "question word id should match")
	_assert_equal(question.correct_answer, "记忆；回忆", "correct answer should be word meaning")
	_assert_true(question.options.has("记忆；回忆"), "options should include correct answer")
	_assert_equal(question.options.size(), 4, "question should include one correct answer and three distractors")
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

func _test_quiz_generator_allows_fewer_unique_options() -> void:
	var words := [
		{
			"id": "small_001",
			"spelling": "memory",
			"phonetic": "/ˈmeməri/",
			"meaning_zh": "记忆",
			"example_en": "Memory helps learning.",
			"example_zh": "记忆有助于学习。"
		},
		{
			"id": "small_002",
			"spelling": "recall",
			"phonetic": "/rɪˈkɔːl/",
			"meaning_zh": "回忆",
			"example_en": "I recall the word.",
			"example_zh": "我回忆起这个单词。"
		},
		{
			"id": "small_003",
			"spelling": "remember",
			"phonetic": "/rɪˈmembər/",
			"meaning_zh": "回忆",
			"example_en": "Remember the lesson.",
			"example_zh": "记住这节课。"
		}
	]
	var generator := QuizGenerator.new()
	var question := generator.create_question(words, "small_001")
	_assert_true(question.ok, "small vocabulary question should be generated")
	_assert_true(question.options.has(question.correct_answer), "small vocabulary options should include correct answer")
	var unique := {}
	for option in question.options:
		unique[option] = true
	_assert_equal(unique.size(), question.options.size(), "small vocabulary options should be unique")
	_assert_equal(question.options.size(), 2, "small vocabulary should include only available unique meanings")

func _test_review_scheduler_advances_intervals() -> void:
	var scheduler := ReviewScheduler.new()
	_assert_equal(scheduler.next_stage(0, true), 1, "new correct answer should move to stage 1")
	_assert_equal(scheduler.next_stage(1, true), 2, "stage 1 correct answer should move to stage 2")
	_assert_equal(scheduler.next_stage(5, true), 5, "max stage should remain capped")
	_assert_equal(scheduler.next_stage(3, false), 1, "wrong answer should reset to stage 1")
	_assert_equal(scheduler.days_for_stage(1), 1, "stage 1 should be 1 day")
	_assert_equal(scheduler.days_for_stage(5), 30, "stage 5 should be 30 days")
	_assert_equal(scheduler.next_review_date("2026-06-21", 1), "2026-06-22", "stage 1 date should add 1 day")
	_assert_equal(scheduler.next_review_date("2026-06-21", 2), "2026-06-24", "stage 2 date should add 3 days")
	_assert_equal(scheduler.next_review_date("2026-06-21", 3), "2026-06-28", "stage 3 date should add 7 days")
	_assert_equal(scheduler.next_review_date("2026-06-21", 4), "2026-07-06", "stage 4 date should add 15 days")
	_assert_equal(scheduler.next_review_date("2026-06-21", 5), "2026-07-21", "stage 5 date should add 30 days")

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
	player.record_answer("beginner_memory_001", true, "2026-06-22")
	player.record_answer("beginner_memory_002", false, "2026-06-22")
	data = player.to_save_data()

	_assert_equal(data.learning.word_records.beginner_memory_001.correct_count, 2, "repeated correct answers should accumulate")
	_assert_equal(data.learning.word_records.beginner_memory_001.review_stage, 2, "repeated correct answer should advance stage")
	_assert_equal(data.learning.word_records.beginner_memory_001.next_review_at, "2026-06-25", "stage 2 should schedule 3 days later")
	_assert_equal(data.learning.word_records.beginner_memory_002.wrong_count, 2, "wrong answers should accumulate")
	_assert_equal(data.learning.word_records.beginner_memory_002.review_stage, 1, "wrong answer should stay/reset to stage 1")
	_assert_equal(data.learning.mistake_word_ids.count("beginner_memory_002"), 1, "mistake book should not duplicate word ids")

func _test_save_manager_round_trips_save_data() -> void:
	var save_manager := SaveManager.new()
	var test_path := "user://test_save_game.json"
	_remove_test_save(test_path)
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	player.record_answer("beginner_memory_001", true, "2026-06-21")
	var saved_ok := save_manager.save_to_path(player.to_save_data(), test_path)
	_assert_true(saved_ok, "save_to_path should return true")
	var loaded := save_manager.load_from_path(test_path)
	_assert_true(loaded.ok, "load_from_path should return ok")
	_assert_equal(loaded.data.player.name, "林安", "loaded player name should match")
	_assert_equal(loaded.data.learning.word_records.beginner_memory_001.correct_count, 1, "loaded correct count should match")
	_remove_test_save(test_path)

func _test_save_manager_returns_error_for_missing_file() -> void:
	var save_manager := SaveManager.new()
	var test_path := "user://missing_save_game.json"
	_remove_test_save(test_path)
	var loaded := save_manager.load_from_path(test_path)
	_assert_true(not loaded.ok, "missing save should fail")
	_assert_equal(loaded.data, {}, "missing save should return empty data")

func _test_save_manager_returns_error_for_invalid_json() -> void:
	var save_manager := SaveManager.new()
	var test_path := "user://invalid_save_game.json"
	_remove_test_save(test_path)
	var file := FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string("{ invalid json")
	var loaded := save_manager.load_from_path(test_path)
	_assert_true(not loaded.ok, "invalid save should fail")
	_assert_equal(loaded.data, {}, "invalid save should return empty data")
	_remove_test_save(test_path)

func _remove_test_save(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func _test_battle_state_applies_correct_and_wrong_answers() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var player := PlayerState.new()
	player.create_new("Lin An", "beginner")
	var battle := BattleState.new()
	battle.start(vocab.words, ["beginner_memory_001", "beginner_memory_002"], player)
	var first_question := battle.current_question()
	var correct_result := battle.answer(first_question.correct_answer, "2026-06-21")
	_assert_true(correct_result.ok, "valid correct result should be ok")
	_assert_true(correct_result.correct, "answering correct option should be correct")
	_assert_equal(correct_result.damage, 10, "correct answer should deal 10 damage")
	_assert_equal(correct_result.boss_hp, 15, "boss hp should drop to 15 after one correct answer")
	var player_data := player.to_save_data()
	_assert_equal(player_data.learning.word_records.beginner_memory_001.correct_count, 1, "correct battle answer should update player record")
	var second_question := battle.current_question()
	var wrong_result := battle.answer("__wrong__", "2026-06-21")
	_assert_true(wrong_result.ok, "valid wrong result should still be ok")
	_assert_true(not wrong_result.correct, "wrong option should fail")
	_assert_equal(wrong_result.damage, 0, "wrong answer should deal 0 damage")
	player_data = player.to_save_data()
	_assert_true(player_data.learning.mistake_word_ids.has("beginner_memory_002"), "wrong battle answer should enter mistake book")
	var summary := battle.summary()
	_assert_equal(summary.correct_count, 1, "summary should count correct answers")
	_assert_equal(summary.wrong_count, 1, "summary should count wrong answers")
	_assert_equal(summary.accuracy, 0.5, "summary accuracy should reflect one correct and one wrong answer")
	_assert_equal(summary.practiced_word_ids.size(), 2, "summary should include two practiced words")
	_assert_equal(summary.practiced_word_ids[0], "beginner_memory_001", "first practiced word should be recorded in order")
	_assert_equal(summary.practiced_word_ids[1], "beginner_memory_002", "second practiced word should be recorded in order")

func _test_battle_state_reaches_victory_after_enough_correct_answers() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var player := PlayerState.new()
	player.create_new("Lin An", "beginner")
	var battle := BattleState.new()
	battle.start(vocab.words, ["beginner_memory_001"], player)
	var result := {}
	for index in range(3):
		var question := battle.current_question()
		result = battle.answer(question.correct_answer, "2026-06-21")
	_assert_true(result.battle_finished, "battle should finish after three correct answers")
	var summary := battle.summary()
	_assert_true(summary.victory, "summary should report victory after boss hp reaches zero")
	_assert_equal(summary.boss_hp, 0, "summary boss hp should be zero after victory")

func _test_battle_state_rejects_invalid_questions() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var player := PlayerState.new()
	player.create_new("Lin An", "beginner")
	var empty_battle := BattleState.new()
	empty_battle.start(vocab.words, [], player)
	var empty_question := empty_battle.current_question()
	_assert_true(not empty_question.ok, "empty quest words should not create a valid question")
	var empty_result := empty_battle.answer("", "2026-06-21")
	_assert_true(not empty_result.ok, "empty quest words should reject scoring")
	var empty_summary := empty_battle.summary()
	_assert_equal(empty_summary.correct_count, 0, "empty quest words should not increment correct count")
	_assert_equal(empty_summary.wrong_count, 0, "empty quest words should not increment wrong count")
	var missing_battle := BattleState.new()
	missing_battle.start(vocab.words, ["missing_word"], player)
	var missing_question := missing_battle.current_question()
	_assert_true(not missing_question.ok, "missing word id should not create a valid question")
	var missing_result := missing_battle.answer("", "2026-06-21")
	_assert_true(not missing_result.ok, "missing word id should reject scoring")
	var missing_summary := missing_battle.summary()
	_assert_equal(missing_summary.boss_hp, 25, "missing word id should not damage boss")

func _test_battle_state_rejects_missing_player_state() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var battle := BattleState.new()
	battle.start(vocab.words, ["beginner_memory_001"], null)
	var question := battle.current_question()
	_assert_true(question.ok, "valid words should still create a question without player state")
	var result := battle.answer(question.correct_answer, "2026-06-21")
	_assert_true(not result.ok, "missing player state should reject scoring")
	_assert_equal(result.damage, 0, "missing player state should deal no damage")
	_assert_equal(result.boss_hp, 25, "missing player state should not damage boss")
	var summary := battle.summary()
	_assert_equal(summary.correct_count, 0, "missing player state should not increment correct count")
	_assert_equal(summary.wrong_count, 0, "missing player state should not increment wrong count")

func _test_battle_state_reuses_current_question_until_answered() -> void:
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var player := PlayerState.new()
	player.create_new("Lin An", "beginner")
	var battle := BattleState.new()
	battle.start(vocab.words, ["beginner_memory_001", "beginner_memory_002"], player)
	var first_question := battle.current_question()
	var cached_question := battle.current_question()
	_assert_equal(cached_question.word_id, first_question.word_id, "current question should keep the same word id before answer")
	_assert_equal(cached_question.correct_answer, first_question.correct_answer, "current question should keep the same correct answer before answer")
	battle.answer(first_question.correct_answer, "2026-06-21")
	var next_question := battle.current_question()
	_assert_equal(next_question.word_id, "beginner_memory_002", "current question should advance after answer")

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
	var required_word_ids: Array = quest.get("required_word_ids", [])
	_assert_true(required_word_ids.size() >= 5, "quest should require at least 5 words")
	_assert_equal(quest.get("battle_id", ""), "battle_mist_monster", "quest should start Mist Monster battle")
	var boss_theme := str(quest.get("boss_theme", ""))
	_assert_true(boss_theme.length() > 0, "quest should include boss theme")
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var word_by_id := {}
	for word in vocab.words:
		word_by_id[word.get("id", "")] = word
	for word_id in required_word_ids:
		_assert_true(word_by_id.has(word_id), "quest required word should exist in beginner vocabulary")
		var word: Dictionary = word_by_id.get(word_id, {})
		_assert_equal(word.get("theme", ""), boss_theme, "quest required word theme should match boss theme")
	var story := _load_json("res://data/story/chapter1_intro.json")
	_assert_equal(story.get("chapter_id", ""), "chapter1", "story chapter should match")
	_assert_equal(story.get("quest_id", ""), quest.get("id", ""), "story quest id should match quest id")
	_assert_true(story.get("dialogue", []).size() >= 3, "story should include at least 3 dialogue lines")
	_assert_equal(story.get("next_scene", ""), "res://scenes/battle/Battle.tscn", "story next scene should match planned battle scene path")

func _test_game_state_starts_new_game() -> void:
	var game_state := GameState.new()
	game_state.start_new_game("林安", "beginner")
	_assert_equal(game_state.player.to_save_data().player.name, "林安", "game state should create player")
	_assert_equal(game_state.selected_route_id, "beginner", "game state should store selected route")
	_assert_equal(game_state.current_quest_path, "res://data/quests/chapter1_main_001.json", "game state should set first quest")

func _test_game_state_loads_from_save() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	player.record_answer("beginner_memory_001", true, "2026-06-21")
	var game_state := GameState.new()
	game_state.load_from_save(player.to_save_data())
	var loaded_data := game_state.player.to_save_data()
	_assert_equal(loaded_data.player.name, "林安", "loaded game state should preserve player name")
	_assert_equal(game_state.selected_route_id, "beginner", "loaded game state should preserve route")
	_assert_equal(loaded_data.learning.word_records.beginner_memory_001.correct_count, 1, "loaded game state should preserve learning data")

func _test_game_state_load_from_save_resets_battle_summary() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var game_state := GameState.new()
	game_state.battle_summary = {"wrong_count": 9}
	game_state.load_from_save(player.to_save_data())
	_assert_equal(game_state.battle_summary, {}, "loading save should reset battle summary")

func _test_game_state_load_from_save_defaults_missing_route() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "")
	var game_state := GameState.new()
	game_state.load_from_save(player.to_save_data())
	_assert_equal(game_state.selected_route_id, "beginner", "blank route should fall back to beginner")

func _test_game_state_load_from_save_defaults_null_route() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var save_data := player.to_save_data()
	save_data.player.route_id = null
	var game_state := GameState.new()
	game_state.load_from_save(save_data)
	_assert_equal(game_state.selected_route_id, "beginner", "null route should fall back to beginner")

func _test_game_state_load_from_save_derives_current_quest_path() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var save_data := player.to_save_data()
	save_data.progress.current_quest_id = "chapter2_main_003"
	var game_state := GameState.new()
	game_state.load_from_save(save_data)
	_assert_equal(game_state.current_quest_path, "res://data/quests/chapter2_main_003.json", "current quest path should derive from save")

func _test_game_state_load_from_save_defaults_blank_quest() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var save_data := player.to_save_data()
	save_data.progress.current_quest_id = ""
	var game_state := GameState.new()
	game_state.load_from_save(save_data)
	_assert_equal(game_state.current_quest_path, "res://data/quests/chapter1_main_001.json", "blank quest should fall back to chapter one")

func _test_game_state_load_from_save_defaults_null_quest() -> void:
	var player := PlayerState.new()
	player.create_new("林安", "beginner")
	var save_data := player.to_save_data()
	save_data.progress.current_quest_id = null
	var game_state := GameState.new()
	game_state.load_from_save(save_data)
	_assert_equal(game_state.current_quest_path, "res://data/quests/chapter1_main_001.json", "null quest should fall back to chapter one")

func _test_mvp_scenes_exist_and_load() -> void:
	var scene_paths := [
		"res://scenes/ui/MainMenu.tscn",
		"res://scenes/ui/RouteSelect.tscn",
		"res://scenes/dialogue/Dialogue.tscn",
		"res://scenes/battle/Battle.tscn",
		"res://scenes/ui/Result.tscn",
		"res://scenes/ui/Home.tscn"
	]
	for scene_path in scene_paths:
		_assert_true(ResourceLoader.exists(scene_path), "scene should exist: %s" % scene_path)
		var scene := ResourceLoader.load(scene_path)
		_assert_true(scene is PackedScene, "scene should load as PackedScene: %s" % scene_path)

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
		instance.free()

func _test_world_scene_exists_and_loads() -> void:
	var scene_path := "res://scenes/world/World.tscn"
	_assert_true(ResourceLoader.exists(scene_path), "world scene should exist")
	var scene := ResourceLoader.load(scene_path)
	_assert_true(scene is PackedScene, "world scene should load as PackedScene")
	if scene is PackedScene:
		var instance: Node = scene.instantiate()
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
		instance.free()

func _test_world_interaction_logic() -> void:
	var world_script := ResourceLoader.load("res://scenes/world/World.gd")
	_assert_true(world_script is Script, "world script should load")
	if world_script is Script:
		var world = world_script.new()
		_assert_equal(world.interaction_message("elder"), "村长：请找回森林入口旁散落的 word fragments。目标：复习 memory 主题词。", "elder interaction should explain learning goal")
		_assert_equal(world.interaction_destination("forest"), "res://scenes/dialogue/Dialogue.tscn", "forest interaction should enter chapter dialogue")
		_assert_equal(world.interaction_message("unknown"), "", "unknown interaction should have no message")
		_assert_equal(world.interaction_destination("unknown"), "", "unknown interaction should have no destination")
		world.free()

func _test_world_input_actions_exist() -> void:
	var actions := ["move_left", "move_right", "move_up", "move_down", "interact"]
	for action in actions:
		_assert_true(InputMap.has_action(action), "input action should exist: %s" % action)

func _test_route_select_enters_world_scene() -> void:
	var script := ResourceLoader.load("res://scenes/ui/RouteSelect.gd")
	_assert_true(script is Script, "route select script should load")
	if script is Script:
		var route_select = script.new()
		_assert_true(route_select.has_method("beginner_destination_scene"), "route select should expose beginner destination")
		if route_select.has_method("beginner_destination_scene"):
			_assert_equal(route_select.beginner_destination_scene(), "res://scenes/world/World.tscn", "beginner route should enter world scene")
		route_select.free()

func _test_home_continue_enters_world_scene() -> void:
	var script := ResourceLoader.load("res://scenes/ui/Home.gd")
	_assert_true(script is Script, "home script should load")
	if script is Script:
		var home = script.new()
		_assert_true(home.has_method("continue_destination_scene"), "home should expose continue destination")
		if home.has_method("continue_destination_scene"):
			_assert_equal(home.continue_destination_scene(), "res://scenes/world/World.tscn", "home continue should return to world scene")
		home.free()

func _test_world_scene_includes_quest_panel() -> void:
	var scene: PackedScene = ResourceLoader.load("res://scenes/world/World.tscn")
	var instance: Node = scene.instantiate()
	var required_nodes := ["QuestPanel", "QuestTitleLabel", "QuestGoalLabel"]
	for node_name in required_nodes:
		_assert_true(instance.find_child(node_name, true, false) != null, "world scene should include %s" % node_name)
	instance.free()

func _test_world_formats_quest_status() -> void:
	var world_script := ResourceLoader.load("res://scenes/world/World.gd")
	_assert_true(world_script is Script, "world script should load for quest status")
	if world_script is Script:
		var world = world_script.new()
		_assert_true(world.has_method("quest_summary_from_data"), "world should format quest summary")
		if world.has_method("quest_summary_from_data"):
			var summary: Dictionary = world.quest_summary_from_data({
				"id": "chapter1_main_001",
				"learning_goal": "practice memory theme words",
				"boss_theme": "memory"
			})
			_assert_true(str(summary.get("title_text", "")).contains("chapter1_main_001"), "quest title should include quest id")
			_assert_true(str(summary.get("goal_text", "")).contains("practice memory theme words"), "quest goal should include learning goal")
			_assert_true(str(summary.get("goal_text", "")).contains("memory"), "quest goal should include boss theme")
		world.free()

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
