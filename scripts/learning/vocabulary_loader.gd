extends RefCounted

const REQUIRED_WORD_FIELDS := [
	"id",
	"spelling",
	"phonetic",
	"meaning_zh",
	"example_en",
	"example_zh",
	"audio",
	"theme",
	"difficulty"
]

func load_vocabulary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "词库文件不存在: %s" % path, "route_id": "", "words": []}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "词库文件无法打开: %s" % path, "route_id": "", "words": []}

	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "词库 JSON 格式错误: %s" % path, "route_id": "", "words": []}

	var errors := validate_vocabulary(parsed)
	if not errors.is_empty():
		return {"ok": false, "error": "\n".join(errors), "route_id": parsed.get("route_id", ""), "words": []}

	return {
		"ok": true,
		"error": "",
		"route_id": parsed["route_id"],
		"route_name": parsed["route_name"],
		"exam_type": parsed["exam_type"],
		"words": parsed["words"]
	}

func validate_vocabulary(data: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for field in ["route_id", "route_name", "exam_type", "words"]:
		if not data.has(field):
			errors.append("词库缺少字段: %s" % field)

	if not data.has("words") or typeof(data["words"]) != TYPE_ARRAY:
		errors.append("词库 words 必须是数组")
		return errors

	for index in data["words"].size():
		var word = data["words"][index]
		if typeof(word) != TYPE_DICTIONARY:
			errors.append("第 %d 个单词不是对象" % index)
			continue
		for field in REQUIRED_WORD_FIELDS:
			if not word.has(field):
				errors.append("单词 %s 缺少字段: %s" % [word.get("id", str(index)), field])
			elif str(word[field]).strip_edges().is_empty():
				errors.append("单词 %s 字段为空: %s" % [word.get("id", str(index)), field])

	return errors
