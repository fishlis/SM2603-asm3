extends SceneTree

#---------
# Verification for the invisible countdown timer on the suspicion meter.
#
# Run from the project root:
#   godot --headless --path . --script scripts/test_countdown.gd
#
# Exits with code 0 when every check passes, 1 on failure.
#---------

const METER_SCENE := preload("res://scenes/suspicion_meter.tscn")

var _checks := 0
var _failures := 0
var _meter: Control


func _initialize() -> void:
	_meter = METER_SCENE.instantiate()
	_meter.name = "SuspicionMeter"
	root.add_child(_meter)

	_test_grace_time()
	_test_default_rise_per_tick()
	_test_flat_during_grace()
	_test_rises_after_grace()
	_test_respects_configured_interval()
	_test_clamps_at_max()
	_test_max_signal_fires()
	_test_stop_countdown_halts_rise()
	_test_restart_resets_countdown()
	_test_empty_prompt_has_no_grace()

	print("")
	if _failures == 0:
		print("ALL %d CHECKS PASSED" % _checks)
		quit(0)
	else:
		print("%d of %d CHECKS FAILED" % [_failures, _checks])
		quit(1)


#---------
# Checks
#---------

func _test_grace_time() -> void:
	var prompt := "Shirt, Pants, Shoes"
	_expect_equal("prompt length", prompt.length(), 19)
	_meter.start_countdown(prompt.length())
	_expect_approx("grace time for 19 characters", _meter.get_grace_time(), 9.5)


func _test_default_rise_per_tick() -> void:
	_expect_approx("default rise per tick", _meter.countdown_rise_per_tick, 5.0)
	_expect_approx("default seconds per character", _meter.seconds_per_character, 0.5)
	_expect_approx("default countdown interval", _meter.countdown_interval, 1.0)


func _test_flat_during_grace() -> void:
	_meter.start_countdown(19)
	_meter.suspicion = 50.0
	_advance(9.5)
	_expect_approx("suspicion unchanged through grace", _meter.suspicion, 50.0)


func _test_rises_after_grace() -> void:
	_meter.start_countdown(19)
	_meter.suspicion = 50.0
	_advance(9.5)
	_advance(1.0)
	_expect_approx("suspicion after 10.5s", _meter.suspicion, 55.0)
	_advance(1.0)
	_expect_approx("suspicion after 11.5s", _meter.suspicion, 60.0)


func _test_respects_configured_interval() -> void:
	_meter.countdown_interval = 2.0
	_meter.countdown_rise_per_tick = 5.0
	_meter.start_countdown(2)  # 1.0s of grace
	_meter.suspicion = 0.0
	_advance(1.0)
	_expect_approx("no rise before grace ends", _meter.suspicion, 0.0)
	_advance(1.0)
	_expect_approx("no rise before first interval elapses", _meter.suspicion, 0.0)
	_advance(2.0)
	_expect_approx("one rise after the interval", _meter.suspicion, 5.0)
	# Restore defaults for the remaining checks.
	_meter.countdown_interval = 1.0
	_meter.countdown_rise_per_tick = 5.0


func _test_clamps_at_max() -> void:
	_meter.suspicion = 99.0
	_meter.add_suspicion(2.0, false)
	_expect_approx("suspicion clamped at max", _meter.suspicion, _meter.max_suspicion)


func _test_max_signal_fires() -> void:
	var fired := [false]
	var meter2: Control = METER_SCENE.instantiate()
	root.add_child(meter2)
	meter2.suspicion_reached_max.connect(func() -> void: fired[0] = true)
	meter2.suspicion = 99.0
	meter2.add_suspicion(2.0, false)
	_expect_true("max suspicion signal fires", fired[0])
	meter2.queue_free()


func _test_stop_countdown_halts_rise() -> void:
	_meter.start_countdown(19)
	_meter.suspicion = 50.0
	_meter.stop_countdown()
	_advance(5.0)
	_expect_approx("suspicion unchanged after stop", _meter.suspicion, 50.0)


func _test_restart_resets_countdown() -> void:
	# A long prompt gives a long grace period; starting a new response must
	# reset the clock rather than inherit the previous one's elapsed time.
	_meter.start_countdown(40)
	_advance(10.0)
	_meter.start_countdown(2)
	_meter.suspicion = 50.0
	_advance(1.0)
	_expect_approx("new countdown starts fresh", _meter.suspicion, 50.0)


func _test_empty_prompt_has_no_grace() -> void:
	_meter.start_countdown(0)
	_expect_approx("zero characters means zero grace", _meter.get_grace_time(), 0.0)


#---------
# Helpers
#---------

# Drives the meter's _process in fixed steps so timing is deterministic.
func _advance(seconds: float, step: float = 0.1) -> void:
	var elapsed := 0.0
	while elapsed < seconds:
		_meter._process(step)
		elapsed += step


func _expect_approx(label: String, actual: float, expected: float) -> void:
	_checks += 1
	if is_equal_approx(actual, expected):
		print("PASS  %s = %s" % [label, actual])
	else:
		_failures += 1
		print("FAIL  %s = %s (expected %s)" % [label, actual, expected])


func _expect_equal(label: String, actual: int, expected: int) -> void:
	_checks += 1
	if actual == expected:
		print("PASS  %s = %d" % [label, actual])
	else:
		_failures += 1
		print("FAIL  %s = %d (expected %d)" % [label, actual, expected])


func _expect_true(label: String, actual: bool) -> void:
	_checks += 1
	if actual:
		print("PASS  %s" % label)
	else:
		_failures += 1
		print("FAIL  %s (expected true)" % label)
