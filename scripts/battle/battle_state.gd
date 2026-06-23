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
	if not last_question.is_empty():
		return last_question
	if required_word_ids.is_empty():
		last_question = {"ok": false, "error": "任务没有绑定单词"}
		return last_question
	var word_id := required_word_ids[current_index % required_word_ids.size()]
	last_question = generator.create_question(words, word_id)
	return last_question

func answer(selected_answer: String, current_date: String) -> Dictionary:
	if player_state == null:
		return _error_result("Battle requires player_state")
	if last_question.is_empty():
		last_question = current_question()
	if not bool(last_question.get("ok", false)):
		return _error_result(str(last_question.get("error", "No valid battle question")))
	var is_correct: bool = selected_answer == str(last_question.get("correct_answer", ""))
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
		"ok": true,
		"correct": is_correct,
		"damage": damage,
		"boss_hp": boss_hp,
		"battle_finished": boss_hp <= 0
	}

func _error_result(message: String) -> Dictionary:
	return {
		"ok": false,
		"error": message,
		"correct": false,
		"damage": 0,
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
