extends Node
#
# EventBus — project-wide signal hub.
#
# Systems emit here; other systems connect here. Keeps cross-system wiring
# out of scene trees, so a UI panel doesn't need a direct reference to the
# student manager (etc.) to know when something happened.
#
# Most signals below are declared upfront even though nothing emits them yet.
# They will be used as gameplay systems land — adding them now means each
# system can connect without waiting for the next one.

# --- Game flow ---------------------------------------------------------------
signal game_started
signal cold_open_finished
signal day1_committed(choices: Dictionary)

# --- Economy -----------------------------------------------------------------
signal cash_changed(new_balance: int)

# --- Time --------------------------------------------------------------------
signal day_advanced
signal month_rolled_over
signal season_changed(season: String)

# --- Students ----------------------------------------------------------------
signal student_applied(application: Dictionary)
signal student_accepted(student_id: String)
signal student_graduated(student_id: String)

# --- Agency ------------------------------------------------------------------
signal reg_notification(reg_id: String)
