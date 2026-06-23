extends Control

const ELDER_HINT := "村长：请找回森林入口旁散落的 word fragments。目标：复习 memory 主题词。"
const FOREST_DESTINATION := "res://scenes/dialogue/Dialogue.tscn"
const DEFAULT_HINT := "靠近村长或森林入口，按 E / Enter / Space 互动"
const FOREST_LOCKED_HINT := "请先与村长交谈，了解 memory 主题词任务。"

var active_interaction := ""
var elder_briefing_complete := false

@onready var hint_label: Label = %HintLabel
@onready var quest_title_label: Label = %QuestTitleLabel
@onready var quest_goal_label: Label = %QuestGoalLabel
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var dialogue_speaker_label: Label = %DialogueSpeakerLabel
@onready var dialogue_text_label: Label = %DialogueTextLabel

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	_update_quest_panel()
	%ObjectiveLabel.text = objective_text(elder_briefing_complete)
	hint_label.text = DEFAULT_HINT
	dialogue_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_perform_interaction()

func interaction_message(interaction_id: String) -> String:
	return interaction_outcome(interaction_id, true).get("message", "")

func interaction_destination(interaction_id: String) -> String:
	return interaction_outcome(interaction_id, true).get("destination", "")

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

func quest_summary_from_data(quest: Dictionary) -> Dictionary:
	var quest_id := str(quest.get("id", "chapter1_main_001"))
	var learning_goal := str(quest.get("learning_goal", "memory theme words"))
	var boss_theme := str(quest.get("boss_theme", "memory"))
	return {
		"title_text": "当前任务：%s" % quest_id,
		"goal_text": "学习目标：%s | Boss theme: %s" % [learning_goal, boss_theme]
	}

func _perform_interaction() -> void:
	var outcome := interaction_outcome(active_interaction, elder_briefing_complete)
	if bool(outcome.get("complete_elder", false)):
		elder_briefing_complete = true
		%ObjectiveLabel.text = objective_text(elder_briefing_complete)

	var message := str(outcome.get("message", ""))
	if not message.is_empty():
		_show_dialogue(str(outcome.get("speaker", "")), message)
		return

	var destination := str(outcome.get("destination", ""))
	if not destination.is_empty():
		get_tree().change_scene_to_file(destination)

func _show_dialogue(speaker: String, message: String) -> void:
	dialogue_speaker_label.text = speaker if not speaker.is_empty() else "提示"
	dialogue_text_label.text = message
	dialogue_panel.visible = true

func _on_dialogue_close_button_pressed() -> void:
	dialogue_panel.visible = false
	hint_label.text = DEFAULT_HINT

func _update_quest_panel() -> void:
	var game_state = get_tree().get_meta("game_state")
	var quest_path := str(game_state.current_quest_path) if game_state != null else "res://data/quests/chapter1_main_001.json"
	var quest := _load_json(quest_path)
	var summary := quest_summary_from_data(quest)
	quest_title_label.text = summary.title_text
	quest_goal_label.text = summary.goal_text

func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _on_elder_area_body_entered(_body: Node2D) -> void:
	active_interaction = "elder"
	hint_label.text = "按 E 与村长交谈"

func _on_elder_area_body_exited(_body: Node2D) -> void:
	if active_interaction == "elder":
		active_interaction = ""
		hint_label.text = DEFAULT_HINT

func _on_forest_entrance_area_body_entered(_body: Node2D) -> void:
	active_interaction = "forest"
	hint_label.text = "按 E 进入森林入口"

func _on_forest_entrance_area_body_exited(_body: Node2D) -> void:
	if active_interaction == "forest":
		active_interaction = ""
		hint_label.text = DEFAULT_HINT
