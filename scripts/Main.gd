extends Control
#
# Main — top-level scene orchestrator.
#
# Owns the currently-displayed screen and swaps it in response to
# EventBus signals. Keeping state transitions here (instead of inside
# each screen) means any screen can stay ignorant of what comes next.

const COLD_OPEN_SCENE := preload("res://scenes/intro/ColdOpen.tscn")
const DAY1_SCENE      := preload("res://scenes/intro/Day1Obligations.tscn")
const MAP_VIEW_SCENE  := preload("res://scenes/game/MapView.tscn")

var _current: Node = null

func _ready() -> void:
	EventBus.cold_open_finished.connect(_on_cold_open_finished)
	EventBus.day1_committed.connect(_on_day1_committed)
	_swap_to(COLD_OPEN_SCENE)

func _swap_to(packed: PackedScene) -> void:
	if _current:
		_current.queue_free()
	_current = packed.instantiate()
	add_child(_current)

func _on_cold_open_finished() -> void:
	_swap_to(DAY1_SCENE)

func _on_day1_committed(_choices: Dictionary) -> void:
	_swap_to(MAP_VIEW_SCENE)
