extends Node
#
# TimeManager — stub.
#
# MVP_SPEC §1: 1 real-world minute = 1 in-game hour while game is open and
# unpaused. Tick loop lands next session along with student scheduling and
# monthly bill deduction. For now we just expose the paused flag and an
# explicit advance_hour() method that other code can call in tests.

var paused: bool = true
var _accumulator: float = 0.0

const SECONDS_PER_GAME_HOUR := 60.0

func _process(_delta: float) -> void:
	# Intentionally inert until the core loop lands.
	pass

func advance_hour() -> void:
	# Placeholder — day/month rollover happens here once wired.
	EventBus.day_advanced.emit()
