extends Node2D

@onready var npc_label = $NPCLabel
@onready var player = $Player
@onready var npc = $NPC
@onready var suspicion_meter = $HUD/SuspicionMeter
@onready var progress_notification = $HUD/ProgressNotification

var current_dialogue := 0
var current_letter_index := 0
var intro_event = false
var can_proceed_to_next_stage = false

var dialogue = preload("res://scripts/Dialogue.gd")
var dialogue_data = dialogue.new()
var current_conversation=[]
var stage_order = [
	"intro",
	"scene1",
	"scene2",
	"scene3"
]
var current_stage_index =0
var is_game_over = false

func _ready():
	suspicion_meter.suspicion_reached_max.connect(_on_suspicion_max)
	start_stage(0)

func start_stage(index: int) -> void:
	current_stage_index = index
	
	match stage_order[index]:
		"intro":
			player.play_alien_idle()
			npc.play_human_idle()
			$Background.use_background_scene("ApartmentSc1")
		"scene1":
			pass
		"scene2":
			$Background.use_background_scene("ApartmentSc2")
		"scene3":
			pass

	var stage_key = stage_order[current_stage_index]
	current_conversation = dialogue_data.conversations[stage_key]
	current_dialogue = 0
	load_dialogue()
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if is_game_over:
		if event is InputEventKey and event.is_pressed() and event.keycode == KEY_R:
			get_tree().reload_current_scene()
		return
	if can_proceed_to_next_stage:	
		if event.keycode == KEY_N:
				progress_notification.hide()
				can_proceed_to_next_stage = false
				start_stage(current_stage_index + 1)
		return
			
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var typed_event = event as InputEventKey

		if typed_event.keycode in [KEY_SHIFT, KEY_ENTER, KEY_KP_ENTER]:
			return
		if typed_event.unicode == 0:
			return



		var key_typed = PackedByteArray([typed_event.unicode]).get_string_from_utf8()
		var prompt = player.get_prompt()

		if current_letter_index >= prompt.length():
			return

		var next_character = prompt.substr(current_letter_index, 1)

		if key_typed == next_character:
			current_letter_index += 1
			player.set_next_character(current_letter_index)
			suspicion_meter.reduce_suspicion(2.0)

			if current_letter_index == prompt.length():
				advance_dialogue()
		else:
			var entry = current_conversation[current_dialogue]
			var penalty = entry.get("supicion_hit", 10.0)
			print("incorrectly typed %s instead of %s" % [key_typed, next_character])
			suspicion_meter.add_suspicion(10.0)

func load_dialogue():
	var entry = current_conversation[current_dialogue]
	npc_label.text = entry["npc"]
	player.set_prompt(entry["player"])
	current_letter_index = 0
	suspicion_meter.start_countdown(entry["player"].length())

func advance_dialogue():
	current_dialogue += 1
	if current_dialogue >= current_conversation.size():
		if stage_order[current_stage_index] == "intro":
			on_intro_finished()
			intro_event = true
			return
		if current_stage_index +1< stage_order.size():
			start_stage(current_stage_index+1)
		else:
			is_game_over = true
			suspicion_meter.stop_countdown()
			npc_label.text = "Mission Complete! You blended in!"
			player.get_node("RichTextLabel").text = "Press R to play again"
			return
	load_dialogue()
	
func _on_suspicion_max():
	is_game_over = true
	suspicion_meter.stop_countdown()
	progress_notification.updateText("You have been caught!
	Press [R] to Retry")

#intro_cutscene
func on_intro_finished():
	suspicion_meter.stop_countdown()
	npc_label.text = ""
	player.set_prompt("")
	print("Intro Dialogue Finished")
	player.play_alien_transform()
	await get_tree().create_timer(3.0).timeout
	npc.play_human_faint()
	
	#sucesfully completed intro level
	await get_tree().create_timer(3.0).timeout
	progress_notification.updateText("Stage 0: Complete!
		You have absorbed the identity of HUMAN TEST SUBJECT A-01.
		Press [N] to Proceed!")
	
	can_proceed_to_next_stage = true
	
#func start_scene1():
	#if intro_event:
		#intro_event = false
		#start_stage(current_stage_index + 1)
