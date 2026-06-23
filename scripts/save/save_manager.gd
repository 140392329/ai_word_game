extends RefCounted

const DEFAULT_SAVE_PATH := "user://save_game.json"

func has_save() -> bool:
	return FileAccess.file_exists(DEFAULT_SAVE_PATH)

func save_game(save_data: Dictionary) -> bool:
	return save_to_path(save_data, DEFAULT_SAVE_PATH)

func load_game() -> Dictionary:
	return load_from_path(DEFAULT_SAVE_PATH)

func save_to_path(save_data: Dictionary, path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(save_data, "\t", false))
	return true

func load_from_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "存档不存在", "data": {}}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "存档无法打开", "data": {}}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return {"ok": false, "error": "存档格式错误", "data": {}}
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档格式错误", "data": {}}
	return {"ok": true, "error": "", "data": parsed}
