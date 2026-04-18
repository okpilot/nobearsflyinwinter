extends Node
#
# SaveManager — stub.
#
# Real autosave (every 30s, human-readable JSON in user://save.json per
# MVP_SPEC §10) lands with the gameplay systems. Stubbed now so anything
# that wants to declare "on save" hooks has a stable reference.

const SAVE_PATH := "user://save.json"

func save() -> void:
	print("[SaveManager] save() — stub, not yet implemented")

func load_game() -> bool:
	print("[SaveManager] load_game() — stub, not yet implemented")
	return false

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
