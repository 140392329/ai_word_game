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
