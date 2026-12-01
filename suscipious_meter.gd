extends Control

signal suspicion_reached_max

@export var max_suspicion: float = 100
@export var bounce_scale: Vector2 = Vector2(1.14, 0.86)
@export var bounce_duration: float = .3

@onready var meter_container: Control = $MeterContainer
@onready var progress_bar: Range = $MeterContainer/ProgressBar
@onready var suspicion_label: Label = $MeterContainer/SuscipiousLevel

var suspicion: float = 0.0
var _bounce_tween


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
	pass
