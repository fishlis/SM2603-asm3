extends Node2D

@onready var npc_label = $NPCLabel
@onready var player = $Player

var current_dialogue := 0
var current_letter_index := 0

var dialogue = preload("res://Dialogue.gd")
var dialogue_data = dialogue.new()
var current_conversation = dialogue_data.conversations["intro"]

func _ready():
	load_dialogue()

func _process(delta: float) -> void:
	pass
	
func _unhandled_input(event: InputEvent) -> void:

	if event is InputEventKey and event.is_pressed() and not event.is_echo():

		var typed_event = event as InputEventKey

		var key_typed = PackedByteArray(
			[typed_event.unicode]
		).get_string_from_utf8()

		var prompt = player.get_prompt()

		if current_letter_index >= prompt.length():
			return

		var next_character = prompt.substr(
			current_letter_index,
			1
		)

		if key_typed == next_character:

			current_letter_index += 1

			player.set_next_character(
				current_letter_index
			)

			if current_letter_index == prompt.length():

				advance_dialogue()

		else:

			print(
				"incorrectly typed %s instead of %s"
				% [key_typed, next_character]
			)
func load_dialogue():

	var entry =  current_conversation[current_dialogue]

	npc_label.text = entry["npc"]

	player.set_prompt(entry["player"])

	current_letter_index = 0
	
func advance_dialogue():

	current_dialogue += 1

	if current_dialogue >= current_conversation.size():

		npc_label.text = "The End"

		player.get_node("RichTextLabel").text = ""

		return

	load_dialogue()
