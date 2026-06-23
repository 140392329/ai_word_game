extends Control

@onready var message_label: Label = %MessageLabel

func _ready() -> void:
	message_label.text = "MVP 当前开放：新手学院。其他路线将在后续版本开放。"

func beginner_destination_scene() -> String:
	return "res://scenes/world/World.tscn"

func _on_beginner_button_pressed() -> void:
	var game_state = get_tree().get_meta("game_state")
	if game_state == null:
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	game_state.selected_route_id = "beginner"
	get_tree().change_scene_to_file(beginner_destination_scene())
