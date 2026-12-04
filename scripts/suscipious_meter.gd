extends Control

signal suspicion_reached_max

@export var max_suspicion: float = 100
@export var bounce_scale: Vector2 = Vector2(1.14, 0.86)
@export var bounce_duration: float = .3

#---------Invisible Countdown Timer---------#
@export var seconds_per_character: float = 0.5
@export var countdown_interval: float = 1.0
@export var countdown_rise_per_tick: float = 5.0

@onready var meter_container: Control = $MeterContainer
@onready var progress_bar: Range = $MeterContainer/ProgressBar
@onready var suspicion_label: Label = $MeterContainer/SuscipiousLevel

var suspicion: float = 0.0
var _bounce_tween

#---------Invisible Countdown Timer---------#
var _countdown_active: bool = false
var _grace_time: float = 0.0
var _countdown_elapsed: float = 0.0
var _countdown_accumulator: float = 0.0
var _countdown_characters: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if progress_bar:
		progress_bar.min_value = 0.0
		progress_bar.max_value = max_suspicion

func add_suspicion(amount: float, trigger_bounce: bool = true) -> void:
	suspicion = clamp(suspicion + amount, 0.0, max_suspicion)
	_refresh_ui()
	if trigger_bounce:
		play_bounce()
	if suspicion >= max_suspicion:
		suspicion_reached_max.emit()
		
func reduce_suspicion(amount: float) -> void:
	suspicion = clamp(suspicion - amount, 0.0, max_suspicion)
	_refresh_ui()

func reset_suspicion() -> void:
	suspicion = 0.0
	_refresh_ui()


#---------Invisible Countdown Timer---------#
# Starts a fresh countdown for a new response. Each character of the response
# grants `seconds_per_character` seconds of grace before the meter starts
# rising. Every `countdown_interval` seconds after that, suspicion climbs by
# `countdown_rise_per_tick`.
func start_countdown(character_count: int) -> void:
	_countdown_characters = maxi(character_count, 0)
	_grace_time = float(_countdown_characters) * seconds_per_character
	_countdown_elapsed = 0.0
	_countdown_accumulator = 0.0
	_countdown_active = true


func stop_countdown() -> void:
	_countdown_active = false
	_countdown_elapsed = 0.0
	_countdown_accumulator = 0.0


# Starts a countdown with an explicit grace period, for scenes that are not
# driven by character count.
func start_countdown_with_grace(grace_seconds: float) -> void:
	_countdown_characters = 0
	_grace_time = maxf(grace_seconds, 0.0)
	_countdown_elapsed = 0.0
	_countdown_accumulator = 0.0
	_countdown_active = true


func get_grace_time() -> float:
	return _grace_time


func is_countdown_active() -> bool:
	return _countdown_active

func play_bounce() -> void:
	if not meter_container:
		return
	if _bounce_tween and _bounce_tween.is_valid():
		_bounce_tween.kill()
		
	meter_container.pivot_offset = meter_container.size*.5
	meter_container.scale = bounce_scale
	
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(
	meter_container,
	"scale",
	Vector2.ONE,
	bounce_duration
	).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
func _refresh_ui() -> void:
	if progress_bar:
		progress_bar.value = suspicion
	if suspicion_label:
		suspicion_label.text = "%d%%" % int(round(suspicion))
	var ratio = suspicion / max_suspicion if max_suspicion > 0.0 else 0.0
	var target_color = Color("#4CAF50")
	if ratio >= .7:
		target_color = Color("#E53935")
	elif ratio >= .35:
		target_color = Color("#FB8C00")
	if progress_bar:
		progress_bar.modulate = target_color
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not _countdown_active:
		return

	_countdown_elapsed += delta

	# Grace period: the meter does not change until every character of the
	# response has had its share of time.
	if _countdown_elapsed < _grace_time:
		return

	# Raise suspicion once per interval, on the second.
	_countdown_accumulator += delta
	while _countdown_accumulator >= countdown_interval:
		_countdown_accumulator -= countdown_interval
		add_suspicion(countdown_rise_per_tick, false)
		if not _countdown_active:
			return
