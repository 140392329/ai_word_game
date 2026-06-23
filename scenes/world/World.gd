extends Control

const ELDER_HINT := "村长：请找回森林入口旁散落的 word fragments。目标：复习 memory 主题词。"
const FOREST_DESTINATION := "res://scenes/dialogue/Dialogue.tscn"
const DEFAULT_HINT := "靠近村长或森林入口，按 E / Enter / Space 互动"

var active_interaction := ""

@onready var hint_label: Label = %HintLabel

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	hint_label.text = DEFAULT_HINT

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
		hint_label.text = DEFAULT_HINT

func _on_forest_entrance_area_body_entered(_body: Node2D) -> void:
	active_interaction = "forest"
	hint_label.text = "按 E 进入森林入口"

func _on_forest_entrance_area_body_exited(_body: Node2D) -> void:
	if active_interaction == "forest":
		active_interaction = ""
		hint_label.text = DEFAULT_HINT
