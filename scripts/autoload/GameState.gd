extends Node
#
# GameState — the single source of truth for player-facing data.
#
# Anything that changes between game sessions lives here. Save/load will
# serialize this node (or a snapshot of it) to JSON. Mutations emit signals
# via EventBus so UI stays in sync without polling.

# --- Identity ----------------------------------------------------------------
var player_name: String = "Your Name Here"
var dto_name: String = ""
var airfield_name: String = ""

# --- Economy -----------------------------------------------------------------
var cash: int = 0
var maintenance_tier: String = ""   # "cheap" | "standard" | "premium"

# --- Calendar ----------------------------------------------------------------
# Start date per MVP_SPEC §1 — 1 April 2026 (Sasha's easter egg).
var date: Dictionary = {"day": 1, "month": 4, "year": 2026}

# --- Fleet / students / reputation ------------------------------------------
var owned_aircraft: Array = []      # populated when a second plane is bought
var leased_aircraft: Array = []     # starts with Dario's Trainer-152
var students: Array = []
var reputation: int = 0

# --- Initialization ----------------------------------------------------------
func _ready() -> void:
	# DataLoader is loaded before us via the autoload order.
	var economy: Dictionary = DataLoader.economy
	if economy.is_empty():
		push_error("GameState: DataLoader.economy is empty — cannot initialize")
		return
	cash = int(economy.get("starting_cash", 0))
	_apply_starting_assets()

func _apply_starting_assets() -> void:
	# Dario's leased Trainer-152 — not owned, monthly fee per economy.json.
	leased_aircraft = [{
		"id": "trainer_152_dario",
		"type_id": "trainer_152",
		"leased_from": "Dario",
		"monthly_fee": int(DataLoader.economy.get("monthly", {}).get("dario_lease", 0)),
		"condition_flavor": "Used. Complains on cold starts."
	}]
	# Random airfield from the pool.
	var pool: Array = DataLoader.airfield_names.get("starter_pool", [])
	if not pool.is_empty():
		airfield_name = pool[randi() % pool.size()]

# --- Mutators (emit EventBus signals so UI stays in sync) --------------------
func set_cash(new_value: int) -> void:
	cash = new_value
	EventBus.cash_changed.emit(cash)

func debit(amount: int) -> void:
	set_cash(cash - amount)

func credit(amount: int) -> void:
	set_cash(cash + amount)
