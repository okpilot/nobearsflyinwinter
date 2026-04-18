extends Control
#
# MapView — placeholder for the actual operations map.
#
# The real one (triangles for aircraft, squares for buildings, dots for
# people — MVP_SPEC §"Visual & UI aesthetic") lands once students, aircraft
# scheduling, and the time tick loop are wired up.
#
# For now it draws a subtle grid and a status line confirming we made it
# through the intro. Also echoes the key GameState values so Sasha can
# eyeball that Day 1 commits landed correctly.

const BG       := Color(0.024, 0.039, 0.024)
const GRID     := Color(0.078, 0.110, 0.078)
const TEXT_AMB := Color(0.842, 0.596, 0.129)
const TEXT_GRN := Color(0.659, 0.788, 0.659)
const TEXT_DIM := Color(0.4, 0.45, 0.4)

const GRID_SPACING := 24.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_labels()
	EventBus.cash_changed.connect(_refresh_stats)
	resized.connect(queue_redraw)

func _draw() -> void:
	# Paint bg + grid directly in the root Control so children (labels)
	# compose on top. No need for child ColorRects.
	draw_rect(Rect2(Vector2.ZERO, size), BG, true)
	var x := 0.0
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), GRID, 1.0)
		x += GRID_SPACING
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), GRID, 1.0)
		y += GRID_SPACING

func _build_labels() -> void:
	var status := Label.new()
	status.text = "— OPERATIONS PENDING —"
	status.add_theme_color_override("font_color", TEXT_AMB)
	status.add_theme_font_size_override("font_size", 18)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.anchor_left = 0.0
	status.anchor_right = 1.0
	status.anchor_top = 0.5
	status.anchor_bottom = 0.5
	status.offset_top = -16
	status.offset_bottom = 16
	add_child(status)

	var sub := Label.new()
	sub.text = "The core loop lands next session. The Agency will wait."
	sub.add_theme_color_override("font_color", TEXT_DIM)
	sub.add_theme_font_size_override("font_size", 12)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.anchor_left = 0.0
	sub.anchor_right = 1.0
	sub.anchor_top = 0.5
	sub.anchor_bottom = 0.5
	sub.offset_top = 12
	sub.offset_bottom = 32
	add_child(sub)

	var stats := Label.new()
	stats.name = "Stats"
	stats.add_theme_color_override("font_color", TEXT_GRN)
	stats.add_theme_font_size_override("font_size", 12)
	stats.anchor_left = 0.0
	stats.anchor_top = 0.0
	stats.offset_left = 24
	stats.offset_top = 20
	stats.offset_right = 600
	stats.offset_bottom = 120
	add_child(stats)
	_refresh_stats(GameState.cash)

func _refresh_stats(_cash: int) -> void:
	var stats: Label = get_node_or_null("Stats")
	if stats == null:
		return
	var lines := [
		"AIRFIELD:       " + GameState.airfield_name,
		"DATE:           %04d-%02d-%02d" % [GameState.date.year, GameState.date.month, GameState.date.day],
		"MAINT TIER:     " + GameState.maintenance_tier.to_upper(),
		"CASH:           €" + _comma(GameState.cash)
	]
	stats.text = "\n".join(lines)

func _comma(n: int) -> String:
	var s := str(abs(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" + out) if n < 0 else out
