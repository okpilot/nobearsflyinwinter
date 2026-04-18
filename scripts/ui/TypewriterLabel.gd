class_name TypewriterLabel
extends RichTextLabel
#
# A RichTextLabel that reveals its text one character at a time.
#
# Used by The Agency's letters (cold open, reg notifications) to get the
# clacking-teletype feel the spec asks for. Emits `finished` when the last
# character is revealed; callers can connect to that before offering an
# ACKNOWLEDGE button.

signal typewriter_finished

@export var char_delay: float = 0.035

var _target_chars: int = 0
var _revealed: int = 0
var _accumulator: float = 0.0
var _running: bool = false

func _ready() -> void:
	bbcode_enabled = true
	fit_content = true
	scroll_active = false
	set_process(false)

func type_text(s: String) -> void:
	text = s
	_target_chars = get_total_character_count()
	_revealed = 0
	_accumulator = 0.0
	visible_characters = 0
	_running = true
	set_process(true)

func skip_to_end() -> void:
	if not _running:
		return
	visible_characters = -1
	_revealed = _target_chars
	_running = false
	set_process(false)
	typewriter_finished.emit()

func is_running() -> bool:
	return _running

func _process(delta: float) -> void:
	_accumulator += delta
	while _accumulator >= char_delay and _revealed < _target_chars:
		_accumulator -= char_delay
		_revealed += 1
		visible_characters = _revealed
	if _revealed >= _target_chars:
		_running = false
		set_process(false)
		typewriter_finished.emit()
