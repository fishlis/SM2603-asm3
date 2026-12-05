extends Node2D

#---------
# The dialogue choice scene (scenes/dialogue_choices.tscn).
#
# Scene 2 lets the player pick one of several replies. Each reply is a button
# that the player clicks; clicking one starts typing it out, character by
# character. The player can click a different reply at any time to switch
# their choice - the reply they picked is darkened so it is obvious which
# one is currently active.
#---------

signal choice_selected(index: int)

const ITEM_FONT := preload("res://assets/font/NewTegomin-Regular.ttf")

const WHITE := Color("#ffffff")
const GREEN := Color("#639765")

# Row backgrounds: unselected rows are slightly lifted, the selected one is
# darkened so the active choice stands out.
const ROW_BG_NORMAL := Color(0, 0, 0, 0.40)
const ROW_BG_SELECTED := Color(0, 0, 0, 0.80)

@export var item_font_size: int = 30
@export var box_width: float = 520.0
@export var box_height: float = 56.0
# Long replies are shrunk so they always fit on one line inside the box.
@export var min_font_size: int = 12
# Space kept free on each side of the text.
@export var text_padding: float = 16.0

var choices: Array = []
var selected_index: int = -1
var typed_index: int = -1
var _typing: bool = false
# The font size each reply was shrunk to, so it can be reapplied on re-render.
var _font_sizes: Array = []

@onready var container: VBoxContainer = $Container
@onready var hint: Label = $Hint


func _ready() -> void:
	pass


#---------
# Setup
#---------

func setup(choice_defs: Array) -> void:
	_clear_choices()
	# Copy the definitions: clearing the UI must never touch Dialogue.gd.
	choices = choice_defs.duplicate(true)
	selected_index = -1
	typed_index = 0
	_typing = false

	for i in choices.size():
		container.add_child(_make_choice_row(i))

	_update_hint()


func _clear_choices() -> void:
	for child in container.get_children():
		# Detach immediately: queue_free() is deferred, so the button would
		# otherwise still be a child and shift the row indices.
		container.remove_child(child)
		child.queue_free()
	choices = []
	_font_sizes = []


# Clears the choices and resets the typing state, so the scene can be shown
# again later.
func hide_choices() -> void:
	_clear_choices()
	selected_index = -1
	typed_index = 0
	_typing = false
	if hint != null:
		hint.text = "Click a reply to start typing."


# Each row is a flat Button with a background ColorRect and a RichTextLabel
# on top of it. The button handles the click, the label draws the text (and
# its colours).
func _make_choice_row(index: int) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(box_width, box_height)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(_on_button_pressed.bind(index))

	var background := ColorRect.new()
	background.name = "Background"
	background.color = ROW_BG_NORMAL
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	button.add_child(background)

	var label := RichTextLabel.new()
	label.name = "Label"
	label.bbcode_enabled = true
	# fit_content would let a long reply stretch the button past the box, so
	# the text is drawn inside the button's own rect instead.
	label.fit_content = false
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("normal_font", ITEM_FONT)
	label.add_theme_color_override("default_color", WHITE)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	# Long replies are shrunk to fit the box on one line.
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var fitted_size: int = _fit_font_size(String(choices[index]["text"]))
	_font_sizes.append(fitted_size)
	label.add_theme_font_size_override("normal_font_size", fitted_size)
	# The outline is scaled down with the text so it stays proportional.
	label.add_theme_constant_override("outline_size", maxi(4, int(round(fitted_size * 0.4))))
	label.text = choices[index]["text"]
	# Stretch the label over the whole button.
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	button.add_child(label)

	return button


# Finds the largest font size (up to `item_font_size`) at which the text still
# fits on one line inside the box.
func _fit_font_size(text: String) -> int:
	var available: float = box_width - text_padding * 2.0
	if available <= 0.0:
		return item_font_size

	var size: int = item_font_size
	while size > min_font_size:
		var width: float = ITEM_FONT.get_string_size(
			text, HORIZONTAL_ALIGNMENT_LEFT, -1, size
		).x
		if width <= available:
			break
		size -= 1
	return maxi(size, min_font_size)


#---------
# Selection
#---------

func _on_button_pressed(index: int) -> void:
	select_choice(index)


# Selects a reply and signals it upwards so the typing can begin. The player
# may switch to a different reply at any point - including part way through
# typing one - which resets the typing progress of the previous reply.
func select_choice(index: int) -> void:
	if index < 0 or index >= choices.size():
		return
	if index == selected_index and _typing:
		# Already the active choice, nothing to change.
		return

	selected_index = index
	typed_index = 0
	_typing = true
	_render_all()
	_update_hint()
	choice_selected.emit(index)


func get_selected_choice() -> Dictionary:
	if selected_index < 0 or selected_index >= choices.size():
		return {}
	return choices[selected_index]


# True while a reply is being typed out.
func is_typing() -> bool:
	return _typing


#---------
# Typing
#---------

# Returns true when the character matched the next expected character.
func type_character(character: String) -> bool:
	if not _typing or selected_index < 0:
		return false
	var choice: Dictionary = get_selected_choice()
	if choice.is_empty():
		return false
	var text: String = choice["text"]
	if typed_index >= text.length():
		return false
	if text[typed_index] != character:
		return false

	typed_index += 1
	_render_choice(selected_index)
	_update_hint()
	return true


# True once the whole reply has been typed out.
func is_fully_typed() -> bool:
	if not _typing or selected_index < 0:
		return false
	var choice: Dictionary = get_selected_choice()
	if choice.is_empty():
		return false
	return typed_index >= String(choice["text"]).length()


#---------
# Rendering
#---------

# Redraws every row, so the new selection is darkened and the old one is
# restored to its normal appearance.
func _render_all() -> void:
	for i in choices.size():
		_render_choice(i)


func _render_choice(index: int) -> void:
	if index < 0 or index >= choices.size():
		return
	var button: Button = container.get_child(index)
	var label: RichTextLabel = button.get_node("Label")
	var background: ColorRect = button.get_node("Background")
	var text: String = choices[index]["text"]

	var is_selected: bool = index == selected_index
	# The chosen reply is darkened, the others are not.
	background.color = ROW_BG_SELECTED if is_selected else ROW_BG_NORMAL

	# Only the active reply shows typing progress.
	var typed: int = typed_index if is_selected else 0

	if typed <= 0:
		label.text = text
		return

	# The typed part turns green, the rest stays white.
	if typed >= text.length():
		label.text = "[color=#%s]%s[/color]" % [GREEN.to_html(false), text]
	else:
		label.text = "[color=#%s]%s[/color][color=#%s]%s[/color]" % [
			GREEN.to_html(false), text.substr(0, typed),
			WHITE.to_html(false), text.substr(typed)]


func _update_hint() -> void:
	if hint == null:
		return
	if not _typing:
		hint.text = "Click a reply to start typing."
		return
	var choice: Dictionary = get_selected_choice()
	if choice.is_empty():
		return
	if is_fully_typed():
		hint.text = "Reply sent."
	else:
		hint.text = "Type: %s" % choice["text"]
