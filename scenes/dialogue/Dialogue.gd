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
