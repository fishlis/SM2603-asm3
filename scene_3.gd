extends Node2D

signal reflex_succeeded
signal reflex_failed
signal reflex_char_typed(new_index: int)
signal reflex_instruction_updated(text: String)
signal add_suspicion_requested(amount: float)
signal game_over_reached(ending_message: String)

@onready var phone_frame: Control = $PhoneFrame
@onready var caller_name_label: Label = $PhoneFrame/Screen/CallerName
@onready var call_status_label: Label = $PhoneFrame/Screen/CallStatus
@onready var phone_dialogue_label: Label = $PhoneFrame/Screen/PhoneDialogue
@onready var reaction_label: Label = $PhoneFrame/Screen/ReactionLabel

var is_in_call: bool = false
var call_seconds: float = 0.0
var _ring_tween: Tween

var _dialogue_data = preload("res://scripts/Dialogue.gd").new()
var _reflex_active: bool = false
var _reflex_target: String = ""
var _reflex_index: int = 0
var _reflex_timer: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	phone_frame.pivot_offset = phone_frame.size * .5
	reflex_succeeded.connect(_on_reflex_succeeded)
	reflex_failed.connect(_on_reflex_failed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_in_call:
		call_seconds += delta
		var mins = int(call_seconds)/60
		var secs = int(call_seconds) %60
		call_status_label.text = "%02d:%02d" % [mins, secs]
	_update_reflex(delta)

func setup_phone(caller: String)-> void:
	caller_name_label.text = caller
	phone_dialogue_label.text = ""
	reaction_label.text = ""
	reaction_label.modulate = Color.WHITE
	cancel_reflex()
	start_ringing()
	
func start_ringing()-> void:
	is_in_call = false
	call_seconds = 0.0
	call_status_label.text = "Incoming Call..."
	reflex_instruction_updated.emit("[Phone Ringing... Mom]\nThe phone on the table is vibrating.")
	_stop_ring_tween()
	phone_frame.pivot_offset = phone_frame.size *.5
	
	_ring_tween = create_tween().set_loops()
	_ring_tween.tween_property(phone_frame, "rotation_degrees", 2.5, .08)
	_ring_tween.tween_property(phone_frame, "rotation_degrees", -2.5, .08)
	_ring_tween.tween_property(phone_frame, "rotation_degrees", 0.0, .08)
	_ring_tween.tween_interval(.6)

func answer_call()-> void:
	_stop_ring_tween()
	is_in_call = true
	call_seconds = 0.0
	call_status_label.text = "In Call 00:00"
	reflex_instruction_updated.emit("")
	reaction_label.text = "Connected"
	reaction_label.modulate = Color("#639765")

func set_phone_dialogue(text: String)-> void:
	phone_dialogue_label.text=text
	
func show_caller_reaction(suspicion_added: float) -> void:
	if suspicion_added <=0.0:
		reaction_label.text = "Mom seems conviced."
		reaction_label.modulate = Color("#FB8CD0")
	elif suspicion_added <= 5.0:
		reaction_label.text = "Mom pauses briefly..."
	else:
		reaction_label.text = "Mom sounds suspicious!"
		reaction_label.modulate = Color("#E53935")
		
func set_custom_reaction(text: String, color: Color) -> void:
	reaction_label.text = text
	reaction_label.modulate = color
	
func end_call(status_text: String = "Call Ended")-> void:
	_stop_ring_tween()
	is_in_call = false
	call_status_label.text = status_text

func start_reflex_challenge()-> void:
	var cfg: Dictionary = _dialogue_data.scene3_endings["reflex"]
	var prompt = String(cfg["prompt"])
	var duration = float(cfg["duration"])
	_reflex_target = prompt
	_reflex_index = 0
	_reflex_timer = duration
	_reflex_active = true
	set_phone_dialogue("Wait... you never say bye like that!")
	reflex_instruction_updated.emit("Hurry! Explain yourself! (%.1fs)" % duration)
	reflex_char_typed.emit(0)

func cancel_reflex()-> void:
	_reflex_active = false
	reflex_instruction_updated.emit("")
	
func is_reflex_active()-> bool:
	return _reflex_active
	
func handle_reflex_key(ch: String)-> void:
	if not _reflex_active:
		return
	if ch == _reflex_target.substr(_reflex_index, 1):
		_reflex_index +=1
		reflex_char_typed.emit(_reflex_index)
		if _reflex_index >= _reflex_target.length():
			_reflex_active = false
			reflex_instruction_updated.emit("")
			reflex_succeeded.emit()
	else:
		reflex_instruction_updated.emit("Wrong key! Hurry! (%.1fs)" %maxf(_reflex_timer, 0.0))
			
func trigger_secret_code_ending()-> void:
	var cfg: Dictionary = _dialogue_data.scene3_endings["secret_code"]
	end_call("Call Ended")
	set_phone_dialogue(String(cfg["phone_text"]))
	set_custom_reaction(String(cfg["reaction_text"]), Color("#639765"))
	await get_tree().create_timer(2.2).timeout
	game_over_reached.emit(String(cfg["ending_text"]))
	
func _on_reflex_succeeded()-> void:
	var cfg: Dictionary = _dialogue_data.scene3_endings["reflex_success"]
	set_phone_dialogue(String(cfg["phone_text"]))
	set_custom_reaction(String(cfg["reaction_text"]), Color("#FB8C00"))
	await get_tree().create_timer(2.5).timeout
	end_call("Call Ended")
	game_over_reached.emit(String(cfg["ending_text"]))
	
func _on_reflex_failed()-> void:
	var cfg: Dictionary = _dialogue_data.scene3_endings["reflex_fail"]
	end_call("Call Ended")
	set_phone_dialogue(String(cfg["phone_text"]))
	set_custom_reaction(String(cfg["reaction_text"]), Color("#E53935"))
	add_suspicion_requested.emit(100.0)
	await get_tree().create_timer(2.5).timeout
	game_over_reached.emit(String(cfg["ending_text"]))
	
func _update_reflex(delta: float)-> void:
	if not _reflex_active:
		return
	_reflex_timer -= delta
	reflex_instruction_updated.emit("HURRY! （%.1fs）" % maxf(_reflex_timer, 0.0))
	if _reflex_timer<=0.0:
		_reflex_active = false
		reflex_instruction_updated.emit("")
		reflex_failed.emit()
		
func _stop_ring_tween()-> void:
	if _ring_tween and _ring_tween.is_valid():
		_ring_tween.kill()
	phone_frame.rotation_degrees = 0.0
