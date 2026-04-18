extends Control
#
# ColdOpen — the opening sequence.
#
# Phase 1: typewriter header on black — "THE AGENCY" + office line + ref code.
# Phase 2: fade to Borko's welcome letter in a bordered panel.
# Phase 3: ACKNOWLEDGE button (also Space/Enter) dismisses and emits
#          EventBus.cold_open_finished.
#
# Everything is built in code rather than in the .tscn so the letter text
# stays in data/agency_quotes.json — Sasha can rewrite Borko's register
# without touching Godot.

const TEXT_GREEN  := Color(0.659, 0.788, 0.659)
const TEXT_AMBER  := Color(0.842, 0.596, 0.129)
const TEXT_MUTED  := Color(0.4, 0.45, 0.4)
const BORDER      := Color(0.165, 0.227, 0.165)
const BG          := Color(0.024, 0.039, 0.024)

enum Phase { HEADER, LETTER, DONE }

var _phase: int = Phase.HEADER
var _header: TypewriterLabel
var _letter_panel: Panel
var _letter_body: TypewriterLabel
var _ack_button: Button
var _hint: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_start_header()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_advance()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()

# --- UI construction ---------------------------------------------------------

func _build_ui() -> void:
	# Full-screen near-black backdrop.
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# Phase 1 header — centered.
	_header = TypewriterLabel.new()
	_header.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_header.anchor_left = 0.5
	_header.anchor_top = 0.5
	_header.anchor_right = 0.5
	_header.anchor_bottom = 0.5
	_header.offset_left = -360
	_header.offset_right = 360
	_header.offset_top = -80
	_header.offset_bottom = 80
	_header.add_theme_color_override("default_color", TEXT_AMBER)
	_header.add_theme_font_size_override("normal_font_size", 20)
	add_child(_header)

	# Phase 2 letter panel — hidden initially.
	_letter_panel = Panel.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = BG
	panel_style.border_color = BORDER
	panel_style.set_border_width_all(1)
	panel_style.content_margin_left = 32
	panel_style.content_margin_right = 32
	panel_style.content_margin_top = 28
	panel_style.content_margin_bottom = 28
	_letter_panel.add_theme_stylebox_override("panel", panel_style)
	_letter_panel.anchor_left = 0.5
	_letter_panel.anchor_right = 0.5
	_letter_panel.anchor_top = 0.5
	_letter_panel.anchor_bottom = 0.5
	_letter_panel.offset_left = -420
	_letter_panel.offset_right = 420
	_letter_panel.offset_top = -240
	_letter_panel.offset_bottom = 240
	_letter_panel.visible = false
	add_child(_letter_panel)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_letter_panel.add_child(margin)

	_letter_body = TypewriterLabel.new()
	_letter_body.add_theme_color_override("default_color", TEXT_GREEN)
	_letter_body.add_theme_font_size_override("normal_font_size", 14)
	_letter_body.fit_content = true
	_letter_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(_letter_body)

	# Acknowledge button — hidden until Phase 2 finishes typing.
	_ack_button = Button.new()
	_ack_button.text = "  ACKNOWLEDGE  "
	_ack_button.anchor_left = 0.5
	_ack_button.anchor_right = 0.5
	_ack_button.anchor_top = 1.0
	_ack_button.anchor_bottom = 1.0
	_ack_button.offset_left = -100
	_ack_button.offset_right = 100
	_ack_button.offset_top = -70
	_ack_button.offset_bottom = -30
	_ack_button.visible = false
	_ack_button.pressed.connect(_on_acknowledge)
	add_child(_ack_button)

	_hint = Label.new()
	_hint.text = "(press space to continue)"
	_hint.add_theme_color_override("font_color", TEXT_MUTED)
	_hint.add_theme_font_size_override("font_size", 11)
	_hint.anchor_left = 0.5
	_hint.anchor_right = 0.5
	_hint.anchor_top = 1.0
	_hint.anchor_bottom = 1.0
	_hint.offset_left = -120
	_hint.offset_right = 120
	_hint.offset_top = -24
	_hint.offset_bottom = -8
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.visible = false
	add_child(_hint)

# --- Phase flow --------------------------------------------------------------

func _start_header() -> void:
	_phase = Phase.HEADER
	var quotes: Dictionary = DataLoader.agency_quotes
	var letterhead: Dictionary = quotes.get("letterhead", {})
	var ref_code: String = quotes.get("cold_open_letter", {}).get("reference_code", "DTO-INIT-01 / Provisional")
	var line1: String = letterhead.get("header_line_1", "THE AGENCY")
	var line2: String = letterhead.get("header_line_2", "Office of Declarations and Compliance")

	var body := "[center][b]%s[/b]\n%s\n\nReference: %s[/center]" % [line1, line2, ref_code]
	_header.typewriter_finished.connect(_on_header_finished, CONNECT_ONE_SHOT)
	_header.type_text(body)

func _on_header_finished() -> void:
	_hint.visible = true

func _start_letter() -> void:
	_phase = Phase.LETTER
	_header.visible = false
	_hint.visible = false
	_letter_panel.visible = true

	var quotes: Dictionary = DataLoader.agency_quotes
	var letter: Dictionary = quotes.get("cold_open_letter", {})
	var letterhead: Dictionary = quotes.get("letterhead", {})
	var salutation: String = letter.get("salutation", "Dear YOUR NAME HERE,")
	var body_lines: Array = letter.get("body", [])
	var sign_off: String = letterhead.get("sign_off", "Kind regards,")
	var signatory: String = letterhead.get("signatory", "Regional Deputy Assistant Under-Secretary Borko")

	var composed := "[color=#d79921]%s[/color]\n\n" % salutation
	for line in body_lines:
		composed += "%s\n\n" % line
	composed += "%s\n[b]%s[/b]" % [sign_off, signatory]

	_letter_body.typewriter_finished.connect(_on_letter_finished, CONNECT_ONE_SHOT)
	_letter_body.type_text(composed)

func _on_letter_finished() -> void:
	_ack_button.visible = true
	_hint.visible = true

func _advance() -> void:
	match _phase:
		Phase.HEADER:
			if _header.is_running():
				_header.skip_to_end()
			else:
				_start_letter()
		Phase.LETTER:
			if _letter_body.is_running():
				_letter_body.skip_to_end()
			else:
				_on_acknowledge()

func _on_acknowledge() -> void:
	if _phase == Phase.DONE:
		return
	_phase = Phase.DONE
	EventBus.cold_open_finished.emit()
