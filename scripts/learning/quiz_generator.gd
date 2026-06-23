extends RefCounted

func create_question(words: Array, word_id: String) -> Dictionary:
	var target := _find_word(words, word_id)
	if target.is_empty():
		return {"ok": false, "error": "找不到单词: %s" % word_id}

	var options: Array[String] = [target["meaning_zh"]]
	for word in words:
		if typeof(word) != TYPE_DICTIONARY:
			continue
		var meaning := str(word.get("meaning_zh", ""))
		if word.get("id", "") != word_id and not meaning.is_empty() and not options.has(meaning):
			options.append(meaning)
		if options.size() >= 4:
			break

	return {
		"ok": true,
		"error": "",
		"word_id": target["id"],
		"spelling": target["spelling"],
		"phonetic": target["phonetic"],
		"example_en": target["example_en"],
		"example_zh": target["example_zh"],
		"correct_answer": target["meaning_zh"],
		"options": options
	}

func _find_word(words: Array, word_id: String) -> Dictionary:
	for word in words:
		if typeof(word) == TYPE_DICTIONARY and word.get("id", "") == word_id:
			return word
	return {}
