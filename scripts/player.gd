extends Node2D

@export var completed_color: Color = Color("1c4920ff")
@export var current_color: Color = Color("9fd970ff")
@export var remaining_color: Color = Color("aaaaaaff")

@onready var prompt = $RichTextLabel

var prompt_text := ""

func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass

#--------Typing Prompt Handling--------#
func set_prompt(new_prompt: String) -> void:
	prompt_text = new_prompt
	set_next_character(0)


func get_prompt() -> String:
	return prompt_text


func set_next_character(next_character_index: int):

	var completed_text = get_bbcode_color_tag(completed_color)
	completed_text += prompt_text.substr(0, next_character_index)
	completed_text += get_bbcode_end_color_tag()


	var current_text = ""

	if next_character_index < prompt_text.length():
		current_text = get_bbcode_color_tag(current_color)
		current_text += prompt_text.substr(next_character_index, 1)
		current_text += get_bbcode_end_color_tag()

	var remaining_text = ""

	if next_character_index + 1 < prompt_text.length():

		remaining_text = get_bbcode_color_tag(remaining_color)

		remaining_text += prompt_text.substr(
			next_character_index + 1,
			prompt_text.length()
		)
		remaining_text += get_bbcode_end_color_tag()

	prompt.parse_bbcode(
		set_center_tags(
			completed_text +
			current_text +
			remaining_text
		)
	)

func set_center_tags(text_to_center: String) -> String:
	return "[center]" + text_to_center + "[/center]"


func get_bbcode_color_tag(color: Color) -> String:
	return "[color=#" + color.to_html(false) + "]"

func get_bbcode_end_color_tag() -> String:
	return "[/color]"

#---------------------------------------------#

#--------Play Animations--------#
func play_alien_idle() -> void: 
	$AnimatedSprite2D.play("alien")
	
	
func play_alien_human_idle() -> void: 
	$AnimatedSprite2D.play("alien_human_idle")
	
func play_alien_human_walk() -> void: 
	$AnimatedSprite2D.play("alien_human_walk")

func play_alien_transform() -> void: 
	$AnimatedSprite2D.play("alien_hypnotize")
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("alien_transform")
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("alien_human_idle")

# The alien hypnotises the human, then goes back to idling.
func play_alien_hypnotize() -> void:
	$AnimatedSprite2D.play("alien_hypnotize")
	await $AnimatedSprite2D.animation_finished
	$AnimatedSprite2D.play("alien")
