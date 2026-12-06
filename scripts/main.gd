extends Node2D

@onready var npc_label = $NPCLabel
@onready var player = $Player
@onready var npc = $NPC
@onready var suspicion_meter = $HUD/SuspicionMeter
@onready var progress_notification = $HUD/ProgressNotification
@onready var clothing_scene = $ClothingScene
@onready var scene2 = $Scene2
@onready var scene3 = $Scene3
@onready var dialogue_choices = $DialogueChoices
@onready var instruction_label: Label = $HUD/InstructionLabel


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
var is_clothing_scene = false
var is_choice_scene = false
var is_neighbor_leaving = false
var is_guy_leaving = false
var is_walking_transition = false
var _player_home_x: float = 0.0
var is_neighbor3_leaving = false
var current_conversation_key := ""

func _ready():
	$HUD.hide()
	$Player.hide()
	$NPC.hide()
	

func _on_start_menu_start_pressed() -> void:
	$StartMenu.hide()
	$HUD.show()
	$Player.show()
	$NPC.show()
	suspicion_meter.suspicion_reached_max.connect(_on_suspicion_max)
	clothing_scene.bad_item_typed.connect(_on_bad_item_typed)
	clothing_scene.completed.connect(_on_clothing_completed)
	dialogue_choices.choice_selected.connect(_on_choice_selected)
	scene3.add_suspicion_requested.connect(func(amount:float): suspicion_meter.add_suspicion(amount))
	scene3.reflex_instruction_updated.connect(_on_scene_3_reflex_instruction_updated)
	_player_home_x = player.position.x
	start_stage(0)



func start_stage(index: int) -> void:
	current_stage_index = index
	is_clothing_scene = false
	clothing_scene.visible = false
	clothing_scene.hide_selection()
	scene2.visible = false
	is_neighbor_leaving = false
	is_guy_leaving = false
	is_neighbor3_leaving = false
	is_choice_scene = false
	dialogue_choices.visible = false
	dialogue_choices.hide_choices()
	npc.visible = true
	player.visible = true
	
	scene3.visible = false
	scene3.cancel_reflex()
	npc_label.visible = true

	match stage_order[index]:
		"intro":
			$Background.visible = true
			player.play_alien_idle()
			npc.play_human_idle()
			$Background.use_background_scene("ApartmentSc1")
		"scene1":
			# The clothing scene provides its own backdrop and its own alien,
			# so the apartment and the human are hidden for now.
			$Background.visible = false
			npc.hide()
			player.hide()
			player.set_prompt("")
			player.get_node("RichTextLabel").text = ""
		"scene2":
			# Scene 2 is its own scene file (scenes/scene_2.tscn), so it brings
			# its own background and its own neighbour.
			$Background.visible = false
			scene2.visible = true
			scene2.reset_characters()
			npc.hide()
			# The disguise from scene 1 carries over.
			player.play_alien_human_idle()
		"scene3":
			$Background.visible = true
			$Background.use_background_scene("ApartmentSc2")
			npc.hide()
			npc_label.visible = false
			player.visible = true
			player.position.x = -180
			scene3.visible = true
			scene3.setup_phone("Mom")
			await _move_player_to(_player_home_x, false)
			

	var stage_key = stage_order[current_stage_index]
	current_conversation_key = stage_key
	current_conversation = dialogue_data.conversations[stage_key]
	current_dialogue = 0
	
	if stage_key == "scene3":
		scene3.end_call("")
		await _move_player_to(_player_home_x, false)
		await get_tree().create_timer(1.5).timeout
		scene3.start_ringing()
	load_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	
	if is_game_over:
		if event is InputEventKey and event.is_pressed() and event.keycode == KEY_R:
			get_tree().reload_current_scene()
		return
	if can_proceed_to_next_stage:
		var stage_key_event := event as InputEventKey
		if stage_key_event != null and stage_key_event.is_pressed() \
				and not stage_key_event.is_echo() and stage_key_event.keycode == KEY_N:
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

		if scene3.is_reflex_active():
			scene3.handle_reflex_key(key_typed)
			return
			
		if is_clothing_scene:
			_handle_clothing_input(key_typed)
			return

		if is_choice_scene:
			_handle_choice_input(key_typed)
			return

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
			print("incorrectly typed %s instead of %s" % [key_typed, next_character])
			suspicion_meter.add_suspicion(10.0)

func load_dialogue():
	var entry = current_conversation[current_dialogue]
	if current_conversation_key =="scene3":
		scene3.set_phone_dialogue(String(entry.get("npc", "")))
		npc_label.text = ""
	else:
		npc_label.text = String(entry.get("npc", ""))
	player.set_prompt(String(entry.get("player", "")))
	current_letter_index = 0

	# A dialogue entry can open the clothing selection instead of a typing
	# prompt. The player then picks items by clicking and typing their names.
	if entry.has("clothing"):
		_enter_clothing_scene(entry["clothing"])
		return

	# A dialogue entry can offer a set of replies to pick from. The player
	# clicks one of them, then types it out.
	if entry.has("choices"):
		_enter_choice_scene(entry["choices"])
		return

	suspicion_meter.start_countdown(entry["player"].length())

func advance_dialogue():
	
	if current_conversation_key == "scene3" and current_dialogue ==0:
		scene3.answer_call()
	current_dialogue += 1
	if current_dialogue >= current_conversation.size():
		if stage_order[current_stage_index] == "intro":
			on_intro_finished()
			intro_event = true
			return
		# In scene 2 the neighbour says goodbye and walks off to the left.
		# Then the guy walks in and takes over the conversation.
		if current_conversation_key == "scene2":
			_neighbor_walk_away()
			return
		if current_conversation_key == "neighbor2":
			_guy_says_goodbye()
			return
		if current_conversation_key == "neighbor3":
			_neighbor3_says_goodbye()
			return
		if current_conversation_key == "scene3":
			scene3.end_call()
		if current_stage_index +1< stage_order.size():
			start_stage(current_stage_index+1)
		else:
			is_game_over = true
			suspicion_meter.stop_countdown()
			npc_label.text = "Mission Complete! You blended in!"
			player.get_node("RichTextLabel").text = "Press R to play again"
			return
	load_dialogue()

# The neighbour walks off to the left and leaves the scene. The stage change
# happens once she is gone.
func _neighbor_walk_away() -> void:
	if is_neighbor_leaving:
		return
	is_neighbor_leaving = true
	suspicion_meter.stop_countdown()
	npc_label.text = ""
	await scene2.walk_away()
	is_neighbor_leaving = false

	# The guy walks in from the right and takes the neighbour's place.
	await scene2.guy_walk_in()

	# The conversation now continues with the guy (see the "neighbor2"
	# conversation in Dialogue.gd).
	current_conversation_key = "neighbor2"
	current_conversation = dialogue_data.conversations["neighbor2"]
	current_dialogue = 0
	load_dialogue()

# The guy has said goodbye, so he walks off to the left and leaves the scene.
# The stage change happens once he is gone.
func _guy_says_goodbye() -> void:
	if is_guy_leaving:
		return
	is_guy_leaving = true
	suspicion_meter.stop_countdown()
	npc_label.text = ""
	await scene2.guy_walk_away()
	is_guy_leaving = false

	# The second neighbour walks in from the right and takes the guy's place.
	await scene2.neighbor3_walk_in()

	# The conversation now continues with her (see the "neighbor3"
	# conversation in Dialogue.gd).
	current_conversation_key = "neighbor3"
	current_conversation = dialogue_data.conversations["neighbor3"]
	current_dialogue = 0
	load_dialogue()

# The second neighbour has said goodbye, so she walks off to the left and
# leaves the scene. The stage change happens once she is gone.
func _neighbor3_says_goodbye() -> void:
	if is_neighbor3_leaving or is_walking_transition:
		return
	is_neighbor3_leaving = true
	suspicion_meter.stop_countdown()
	npc_label.text = ""
	await scene2.neighbor3_walk_away()
	is_neighbor3_leaving = false

	if current_stage_index +1 < stage_order.size() and stage_order[current_stage_index + 1] == "scene3":
		await _move_player_to(180.0, true)
	_end_scene2()
	
# The player leave
func _move_player_to(target_x: float, hide_at_end: bool, walk_speed: float = 230.0) -> void:
	if player == null or is_walking_transition:
		return
	is_walking_transition = true
	player.show()

	if player.has_method("play_alien_human_walk"):
		player.play_alien_human_walk()
	elif player.has_method("play_walk"):
		player.play_walk()

	var distance: float = absf(player.position.x - target_x)
	var duration: float = maxf(distance / walk_speed, 0.1)
	var tween := create_tween()
	tween.tween_property(player, "position:x", target_x, duration)
	await tween.finished

	player.position.x = target_x
	if hide_at_end:
		player.hide()
	else:
		player.play_alien_human_idle()
	is_walking_transition = false
	
# The last conversation in scene 2 is over, so the scene ends.
func _end_scene2() -> void:
	if current_stage_index + 1 < stage_order.size():
		start_stage(current_stage_index + 1)
	else:
		is_game_over = true
		suspicion_meter.stop_countdown()
		npc_label.text = "Mission Complete! You blended in!"
		player.get_node("RichTextLabel").text = "Press R to play again"

func _on_suspicion_max():
	is_game_over = true
	suspicion_meter.stop_countdown()
	player.set_prompt("")
	progress_notification.updateText("You have been caught!\nPress [R] to Retry")
	progress_notification.show()

#intro_cutscene
func on_intro_finished():
	suspicion_meter.stop_countdown()
	npc_label.text = ""
	player.set_prompt("")
	print("Intro Dialogue Finished")
	# The alien hypnotises the human, then goes back to idling. The disguise
	# transformation itself is saved for scene 1.
	await player.play_alien_hypnotize()
	npc.play_human_faint()

	#sucesfully completed intro level
	await get_tree().create_timer(3.0).timeout
	progress_notification.updateText("Scene 0: Complete!\n\t\tYou have taken down HUMAN TEST SUBJECT A-01.\n\t\tPress [N] to Proceed!")

	can_proceed_to_next_stage = true

#---------
# Dialogue Choice Scene
#---------

func _enter_choice_scene(choice_defs: Array) -> void:
	is_choice_scene = true
	dialogue_choices.visible = true
	dialogue_choices.setup(choice_defs)
	# The prompt is emptied: the player picks a reply before typing.
	player.set_prompt("")
	player.get_node("RichTextLabel").text = ""
	# The player gets the same flat grace period before the meter starts rising.
	suspicion_meter.start_countdown_with_grace(15.0)

func _on_choice_selected(index: int) -> void:
	# The reply is now being typed, so start the countdown for its length.
	var choice: Dictionary = dialogue_choices.get_selected_choice()
	if choice.is_empty():
		return
	suspicion_meter.start_countdown(String(choice["text"]).length())

func _handle_choice_input(key_typed: String) -> void:
	if dialogue_choices.type_character(key_typed):
		suspicion_meter.reduce_suspicion(2.0)
		if dialogue_choices.is_fully_typed():
			_finish_choice()
		return
	print("incorrectly typed %s" % key_typed)
	suspicion_meter.add_suspicion(10.0)

func _finish_choice() -> void:
	var choice: Dictionary = dialogue_choices.get_selected_choice()
	if choice.is_empty():
		return
	# The reply raises the suspicion meter by the amount the remarks describe.
	var penalty: float = float(choice.get("suspicion", 0.0))
	if penalty > 0.0:
		print("choice raises suspicion by %s" % penalty)
		suspicion_meter.add_suspicion(penalty)
	is_choice_scene = false
	dialogue_choices.visible = false
	
	var entry = current_conversation[current_dialogue]
	if current_conversation_key == "scene3" and entry.get("is_goodbye_choice", false):
		suspicion_meter.stop_countdown()
		if choice.get("is_secret_code", false):
			scene3.trigger_secret_code_ending()
		else:
			scene3.start_reflex_challenge()
		return
		
	if current_conversation_key == "scene3":
		scene3.show_caller_reaction(penalty)
	advance_dialogue()


#---------
# Clothing Selection Scene
#---------

func _enter_clothing_scene(item_defs: Array) -> void:
	is_clothing_scene = true
	clothing_scene.visible = true
	clothing_scene.setup(item_defs)
	# The player gets a flat 15 seconds before the meter starts rising.
	suspicion_meter.start_countdown_with_grace(15.0)

func _handle_clothing_input(key_typed: String) -> void:
	if clothing_scene.type_character(key_typed):
		suspicion_meter.reduce_suspicion(2.0)
	else:
		print("incorrectly typed %s" % key_typed)
		suspicion_meter.add_suspicion(10.0)

func _on_bad_item_typed(item_name: String) -> void:
	print("bad item typed: %s" % item_name)
	suspicion_meter.add_suspicion(10.0)

func _on_clothing_completed() -> void:
	# All the correct items are on. The alien now transforms into its human
	# disguise, and scene 2 starts once the animation has finished.
	is_clothing_scene = false
	suspicion_meter.stop_countdown()
	clothing_scene.play_transform()
	await clothing_scene.transform_finished
	advance_dialogue()



func _on_scene_3_add_suspicion_requested(amount: float) -> void:
	suspicion_meter.add_suspicion(amount)


func _on_scene_3_game_over_reached(ending_message: String) -> void:
	is_game_over = true
	suspicion_meter.stop_countdown()
	player.set_prompt("")
	progress_notification.updateText(ending_message)
	progress_notification.show()
	instruction_label.text = ""




func _on_scene_3_reflex_failed() -> void:
	pass # Replace with function body.
	



func _on_scene_3_reflex_succeeded() -> void:
	pass # Replace with function body.


func _on_scene_3_reflex_char_typed(new_index: int) -> void:
	if new_index == 0:
		var prompt = String(dialogue_data.scene3_endings["reflex"]["prompt"])
		current_letter_index = 0
		player.set_prompt(prompt)
		player.set_next_character(0)
	else:
		current_letter_index = new_index
		player.set_next_character(new_index)


func _on_scene_3_reflex_instruction_updated(text: String) -> void:
	if instruction_label == null:
		return
	instruction_label.text = text
	instruction_label.visible = not text.is_empty()
