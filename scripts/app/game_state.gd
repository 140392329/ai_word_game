extends RefCounted

const PlayerState := preload("res://scripts/player/player_state.gd")

var player := PlayerState.new()
var selected_route_id := ""
var current_quest_path := "res://data/quests/chapter1_main_001.json"
var battle_summary: Dictionary = {}

func start_new_game(player_name: String, route_id: String) -> void:
	selected_route_id = route_id
	player.create_new(player_name, route_id)
	current_quest_path = "res://data/quests/chapter1_main_001.json"
	battle_summary = {}

func load_from_save(save_data: Dictionary) -> void:
	player.load_from_save(save_data)
	var raw_route_id = save_data.get("player", {}).get("route_id", null)
	selected_route_id = "beginner" if raw_route_id == null or str(raw_route_id).is_empty() else str(raw_route_id)

	var raw_quest_id = save_data.get("progress", {}).get("current_quest_id", null)
	var current_quest_id := "chapter1_main_001" if raw_quest_id == null or str(raw_quest_id).is_empty() else str(raw_quest_id)
	current_quest_path = "res://data/quests/%s.json" % current_quest_id
	battle_summary = {}
