extends RefCounted

const ReviewScheduler := preload("res://scripts/learning/review_scheduler.gd")

var data: Dictionary = {}
var scheduler := ReviewScheduler.new()

func create_new(player_name: String, route_id: String) -> void:
	data = {
		"player": {
			"name": player_name,
			"route_id": route_id,
			"level": 1,
			"experience": 0
		},
		"progress": {
			"chapter": 1,
			"current_quest_id": "chapter1_main_001",
			"completed_quests": []
		},
		"learning": {
			"word_records": {},
			"mistake_word_ids": [],
			"favorite_word_ids": []
		}
	}

func load_from_save(save_data: Dictionary) -> void:
	data = save_data.duplicate(true)

func record_answer(word_id: String, answered_correctly: bool, current_date: String) -> void:
	var records: Dictionary = data["learning"]["word_records"]
	if not records.has(word_id):
		records[word_id] = {
			"correct_count": 0,
			"wrong_count": 0,
			"review_stage": 0,
			"next_review_at": ""
		}

	var record: Dictionary = records[word_id]
	if answered_correctly:
		record["correct_count"] += 1
		data["player"]["experience"] += 10
	else:
		record["wrong_count"] += 1
		var mistakes: Array = data["learning"]["mistake_word_ids"]
		if not mistakes.has(word_id):
			mistakes.append(word_id)

	var next_stage_value := scheduler.next_stage(int(record["review_stage"]), answered_correctly)
	record["review_stage"] = next_stage_value
	record["next_review_at"] = scheduler.next_review_date(current_date, next_stage_value)

func complete_current_quest() -> void:
	var quest_id: String = data["progress"]["current_quest_id"]
	var completed: Array = data["progress"]["completed_quests"]
	if not completed.has(quest_id):
		completed.append(quest_id)

func to_save_data() -> Dictionary:
	return data.duplicate(true)
