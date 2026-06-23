extends Control

const SaveManager := preload("res://scripts/save/save_manager.gd")

@onready var summary_label: Label = %SummaryLabel

func _ready() -> void:
	if not get_tree().has_meta("game_state"):
		get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
		return
	var game_state = get_tree().get_meta("game_state")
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
