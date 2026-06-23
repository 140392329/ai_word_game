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
@onready var option_buttons: Array[Button] = [%OptionA, %OptionB, %OptionC, %OptionD]

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var game_state = get_tree().get_meta("game_state")
	var loader := VocabularyLoader.new()
	var vocab := loader.load_vocabulary("res://data/vocabulary/beginner.json")
	var quest := _load_json("res://data/quests/chapter1_main_001.json")
	if not bool(vocab.get("ok", false)) or quest.is_empty():
		feedback_label.text = "战斗数据加载失败。"
		return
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
	if not bool(current_question.get("ok", false)):
		feedback_label.text = str(current_question.get("error", "题目生成失败。"))
		return
	hp_label.text = "Word Keeper HP %d / Mist Monster HP %d" % [battle.player_hp, battle.boss_hp]
	word_label.text = "Fireball: %s 的正确释义是？" % current_question.spelling
	phonetic_label.text = current_question.phonetic
	example_label.text = "%s\n%s" % [current_question.example_en, current_question.example_zh]
	for i in option_buttons.size():
		var button := option_buttons[i]
		if i < current_question.options.size():
			button.text = current_question.options[i]
			button.visible = true
			button.disabled = false
		else:
			button.visible = false

func _answer(index: int) -> void:
	var selected := str(option_buttons[index].text)
	var result := battle.answer(selected, Time.get_date_string_from_system())
	if not bool(result.get("ok", false)):
		feedback_label.text = str(result.get("error", "答题失败。"))
		return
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
