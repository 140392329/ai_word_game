extends Control

@onready var status_label: Label = %StatusLabel

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var game_state = get_tree().get_meta("game_state")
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

func continue_destination_scene() -> String:
	return "res://scenes/world/World.tscn"

func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file(continue_destination_scene())
