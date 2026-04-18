extends Node
#
# DataLoader — reads every data/*.json at boot and exposes them as dictionaries.
#
# Why up front: the spec is canonical. If a data file is malformed, we fail
# loud rather than shipping silent fallback values that hide typos from Sasha
# while he's tuning balance numbers.
#
# Access: DataLoader.economy, DataLoader.regs, etc. (properties set below.)

const DATA_DIR := "res://data/"

var economy: Dictionary = {}
var aircraft_types: Dictionary = {}
var student_names: Dictionary = {}
var student_traits: Dictionary = {}
var airfield_names: Dictionary = {}
var agency_regs: Dictionary = {}
var agency_quotes: Dictionary = {}

func _ready() -> void:
	economy        = _load_json("economy.json")
	aircraft_types = _load_json("aircraft_types.json")
	student_names  = _load_json("student_names.json")
	student_traits = _load_json("student_traits.json")
	airfield_names = _load_json("airfield_names.json")
	agency_regs    = _load_json("agency_regs.json")
	agency_quotes  = _load_json("agency_quotes.json")

func _load_json(filename: String) -> Dictionary:
	var path := DATA_DIR + filename
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("DataLoader: cannot open %s (err=%s)" % [path, FileAccess.get_open_error()])
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null:
		push_error("DataLoader: JSON parse failed for %s" % path)
		return {}
	if not parsed is Dictionary:
		push_error("DataLoader: %s root must be a JSON object" % path)
		return {}
	return parsed
