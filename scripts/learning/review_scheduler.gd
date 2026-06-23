extends RefCounted

const INTERVAL_DAYS := [1, 3, 7, 15, 30]

func next_stage(current_stage: int, answered_correctly: bool) -> int:
	if not answered_correctly:
		return 1
	return clampi(current_stage + 1, 1, INTERVAL_DAYS.size())

func days_for_stage(stage: int) -> int:
	var index := clampi(stage, 1, INTERVAL_DAYS.size()) - 1
	return INTERVAL_DAYS[index]

func next_review_date(current_date: String, stage: int) -> String:
	var parts := current_date.split("-")
	if parts.size() != 3:
		push_error("Invalid review date: %s" % current_date)
		return current_date

	var date := {
		"year": int(parts[0]),
		"month": int(parts[1]),
		"day": int(parts[2]),
		"hour": 0,
		"minute": 0,
		"second": 0
	}
	var unix := Time.get_unix_time_from_datetime_dict(date)
	unix += days_for_stage(stage) * 24 * 60 * 60
	var next := Time.get_datetime_dict_from_unix_time(unix)
	return "%04d-%02d-%02d" % [next.year, next.month, next.day]
