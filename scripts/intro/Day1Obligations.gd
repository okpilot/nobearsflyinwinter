extends Control
#
# Day1Obligations — the first interactive screen.
#
# Per MVP_SPEC §"Day 1 obligations": player picks a maintenance tier and
# pays two non-negotiable fees (DTO declaration + first month's insurance).
# Until a tier is chosen the ACKNOWLEDGE AND PROCEED button is disabled.
#
# Layout (table-style per STYLE_NORTH_STAR — no dashboardy widgets):
#
#   [ MAINTENANCE CONTRACT          ]      [ IMMEDIATE OBLIGATIONS      ]
#   (o) Cheap     €200/mo                  DTO DECLARATION FEE    − €1,500
#   ( ) Standard  €500/mo                  INSURANCE (MONTH 1)      − €400
#   ( ) Premium   €1,200/mo                MAINTENANCE (MONTH 1)     ---
#                                          OPENING BALANCE        €11,347
#                                          BALANCE AFTER           €X,XXX
#
#                       [ ACKNOWLEDGE AND PROCEED ]

const TEXT_GREEN := Color(0.659, 0.788, 0.659)
const TEXT_AMBER := Color(0.842, 0.596, 0.129)
const TEXT_MUTED := Color(0.4, 0.45, 0.4)
const TEXT_OFF_WHITE := Color(0.910, 0.898, 0.871)
const BG         := Color(0.024, 0.039, 0.024)
const BORDER     := Color(0.165, 0.227, 0.165)

var _selected_tier: String = ""
var _tier_monthly_cost: Dictionary = {}
var _dto_fee: int = 0
var _insurance_monthly: int = 0
var _starting_cash: int = 0

var _tier_buttons: Dictionary = {}       # tier_id -> CheckBox
var _maint_amount_label: Label = null    # live-updated ledger entry
var _balance_amount_label: Label = null
var _proceed_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_read_economy()
	_build_ui()

func _read_economy() -> void:
	var economy: Dictionary = DataLoader.economy
	var monthly: Dictionary = economy.get("monthly", {})
	_tier_monthly_cost = {
		"cheap":    int(monthly.get("maintenance_cheap", 0)),
		"standard": int(monthly.get("maintenance_standard", 0)),
		"premium":  int(monthly.get("maintenance_premium", 0))
	}
	_dto_fee = int(economy.get("dto_declaration_fee", 0))
	_insurance_monthly = int(monthly.get("insurance", 0))
	_starting_cash = GameState.cash

# --- UI ----------------------------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var banner := Label.new()
	banner.text = "DTO-INIT-01 / PROVISIONAL    ·    DAY 1 OBLIGATIONS    ·    " + GameState.airfield_name
	banner.add_theme_color_override("font_color", TEXT_AMBER)
	banner.add_theme_font_size_override("font_size", 14)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.anchor_left = 0.0
	banner.anchor_right = 1.0
	banner.anchor_top = 0.0
	banner.offset_top = 24
	banner.offset_bottom = 48
	add_child(banner)

	var columns := HBoxContainer.new()
	columns.anchor_left = 0.0
	columns.anchor_right = 1.0
	columns.anchor_top = 0.0
	columns.anchor_bottom = 1.0
	columns.offset_left = 80
	columns.offset_right = -80
	columns.offset_top = 96
	columns.offset_bottom = -120
	columns.add_theme_constant_override("separation", 64)
	add_child(columns)

	columns.add_child(_build_maintenance_column())
	columns.add_child(_build_ledger_column())

	_proceed_button = Button.new()
	_proceed_button.text = "  ACKNOWLEDGE AND PROCEED  "
	_proceed_button.disabled = true
	_proceed_button.anchor_left = 0.5
	_proceed_button.anchor_right = 0.5
	_proceed_button.anchor_top = 1.0
	_proceed_button.anchor_bottom = 1.0
	_proceed_button.offset_left = -150
	_proceed_button.offset_right = 150
	_proceed_button.offset_top = -72
	_proceed_button.offset_bottom = -32
	_proceed_button.pressed.connect(_on_proceed)
	add_child(_proceed_button)

	var hint := Label.new()
	hint.text = "A tier must be selected. The Agency does not accept deferrals."
	hint.add_theme_color_override("font_color", TEXT_MUTED)
	hint.add_theme_font_size_override("font_size", 11)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.anchor_left = 0.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_top = -24
	hint.offset_bottom = -8
	add_child(hint)

func _build_maintenance_column() -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 16)

	col.add_child(_heading("MAINTENANCE CONTRACT"))
	col.add_child(_rule())

	var flavor: Dictionary = DataLoader.agency_quotes.get("maintenance_flavor", {})
	_add_tier_option(col, "cheap",    "Cheap Maintenance",    _tier_monthly_cost["cheap"],    flavor.get("cheap", ""))
	_add_tier_option(col, "standard", "Standard Maintenance", _tier_monthly_cost["standard"], flavor.get("standard", ""))
	_add_tier_option(col, "premium",  "Premium Maintenance",  _tier_monthly_cost["premium"],  flavor.get("premium", ""))

	return col

func _add_tier_option(parent: Control, tier_id: String, title: String, monthly: int, flavor: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)

	var cb := CheckBox.new()
	cb.text = "%s    €%s / mo" % [title, _comma(monthly)]
	cb.toggled.connect(func(pressed: bool): _on_tier_toggled(tier_id, pressed))
	_tier_buttons[tier_id] = cb
	row.add_child(cb)

	var flavor_label := Label.new()
	flavor_label.text = "    " + flavor
	flavor_label.add_theme_color_override("font_color", TEXT_MUTED)
	flavor_label.add_theme_font_size_override("font_size", 12)
	row.add_child(flavor_label)

	parent.add_child(row)

func _build_ledger_column() -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)

	col.add_child(_heading("IMMEDIATE OBLIGATIONS"))
	col.add_child(_rule())

	col.add_child(_make_row("DTO DECLARATION FEE", "one-time", "\u2212 \u20AC" + _comma(_dto_fee), TEXT_GREEN))
	col.add_child(_make_row("INSURANCE (MONTH 1)", "monthly recurring", "\u2212 \u20AC" + _comma(_insurance_monthly), TEXT_GREEN))

	var maint_row := _make_row("MAINTENANCE (MONTH 1)", "pending tier selection", "---", TEXT_MUTED)
	_maint_amount_label = maint_row.get_meta("amount_label") as Label
	col.add_child(maint_row)

	col.add_child(_rule())

	col.add_child(_make_row("OPENING BALANCE", "", "\u20AC" + _comma(_starting_cash), TEXT_OFF_WHITE))

	var balance_row := _make_row("BALANCE AFTER", "", "\u20AC" + _comma(_compute_balance_after()), TEXT_AMBER)
	_balance_amount_label = balance_row.get_meta("amount_label") as Label
	col.add_child(balance_row)

	return col

func _make_row(title: String, note: String, amount: String, amount_color: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 0)
	var t := Label.new()
	t.text = title
	title_col.add_child(t)
	if note != "":
		var n := Label.new()
		n.text = "  " + note
		n.add_theme_color_override("font_color", TEXT_MUTED)
		n.add_theme_font_size_override("font_size", 11)
		title_col.add_child(n)
	row.add_child(title_col)

	var amt := Label.new()
	amt.text = amount
	amt.add_theme_color_override("font_color", amount_color)
	row.add_child(amt)
	row.set_meta("amount_label", amt)
	return row

func _heading(text: String) -> Label:
	var h := Label.new()
	h.text = text
	h.add_theme_color_override("font_color", TEXT_AMBER)
	return h

func _rule() -> ColorRect:
	var r := ColorRect.new()
	r.color = BORDER
	r.custom_minimum_size = Vector2(0, 1)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return r

# --- State -------------------------------------------------------------------

func _on_tier_toggled(tier_id: String, pressed: bool) -> void:
	if not pressed:
		# Allow deselect only if user is clicking the currently-selected tier.
		if _selected_tier == tier_id:
			_selected_tier = ""
			_proceed_button.disabled = true
			_refresh_ledger()
		return
	_selected_tier = tier_id
	# Radio behavior — untoggle the other two checkboxes.
	for id in _tier_buttons.keys():
		if id != tier_id:
			(_tier_buttons[id] as CheckBox).set_pressed_no_signal(false)
	_proceed_button.disabled = false
	_refresh_ledger()

func _refresh_ledger() -> void:
	if _selected_tier == "":
		_maint_amount_label.text = "---"
		_maint_amount_label.add_theme_color_override("font_color", TEXT_MUTED)
	else:
		var m: int = _tier_monthly_cost[_selected_tier]
		_maint_amount_label.text = "\u2212 \u20AC" + _comma(m)
		_maint_amount_label.add_theme_color_override("font_color", TEXT_GREEN)
	_balance_amount_label.text = "\u20AC" + _comma(_compute_balance_after())

func _compute_balance_after() -> int:
	var total := _starting_cash - _dto_fee - _insurance_monthly
	if _selected_tier != "":
		total -= int(_tier_monthly_cost[_selected_tier])
	return total

func _on_proceed() -> void:
	if _selected_tier == "":
		return
	GameState.maintenance_tier = _selected_tier
	var maint_cost := int(_tier_monthly_cost[_selected_tier])
	GameState.debit(_dto_fee + _insurance_monthly + maint_cost)
	var choices := {
		"maintenance_tier": _selected_tier,
		"debited": _dto_fee + _insurance_monthly + maint_cost
	}
	EventBus.day1_committed.emit(choices)

# --- Utility -----------------------------------------------------------------

func _comma(n: int) -> String:
	# Format 11347 -> "11,347". GDScript has no built-in grouping.
	var s := str(abs(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" + out) if n < 0 else out
