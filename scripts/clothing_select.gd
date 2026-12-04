extends Node2D

#---------
# The clothing selection scene (scenes/scene_1.tscn).
#
# Each illustration in the scene is a clickable clothing item. Clicking one
# selects it, then the player types its name out character by character.
#
# Colour rules:
#   - every label starts white
#   - characters turn green as they are typed
#   - good items stay green once fully typed
#   - bad items turn fully red once fully typed
#---------

signal bad_item_typed(item_name: String)
signal selection_changed(item_name: String)
signal completed()
signal transform_finished()

const ITEM_FONT := preload("res://assets/font/NewTegomin-Regular.ttf")

const WHITE := Color("#9a9a9a")
const GREEN := Color("#639765")
const RED := Color("#e53935")

@export var item_font_size: int = 30
@export var label_width: float = 320.0

var items: Array = []
var selected_index: int = -1
var _completion_emitted: bool = false

@onready var hint: Label = $Hint


func _ready() -> void:
	pass


#---------
# Setup
#---------

func setup(item_defs: Array) -> void:
	_clear_items()
	_completion_emitted = false
	for def in item_defs:
		var sprite: Sprite2D = get_node_or_null(def["node"])
		if sprite == null:
			push_warning("clothing item node not found: %s" % def["node"])
			continue
		var label: RichTextLabel = get_node_or_null(def.get("label", ""))
		if label == null:
			label = _make_label()
			add_child(label)
			_place_label_below(sprite, label)
		var index := items.size()
		items.append({
			"name": def["name"],
			"good": def["good"],
			"node": def["node"],
			"typed": 0,
			"completed": false,
			"sprite": sprite,
			"label": label,
		})
		_render_item(index)
	selected_index = -1
	_update_hint()


func _clear_items() -> void:
	for item in items:
		var label: RichTextLabel = item["label"]
		# Only labels this script created are freed; scene labels are reused.
		if label != null and label.get_parent() == self and label.get_meta("generated", false):
			label.queue_free()
	items.clear()


func _make_label() -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.scroll_active = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("normal_font", ITEM_FONT)
	label.add_theme_font_size_override("normal_font_size", item_font_size)
	label.set_meta("generated", true)
	return label


# The illustration PNGs have large transparent margins, so the label is placed
# under the visible artwork rather than under the texture box.
func _place_label_below(sprite: Sprite2D, label: RichTextLabel) -> void:
	var rect := _content_rect(sprite)
	label.size = Vector2(label_width, item_font_size + 12.0)
	label.position = Vector2(
		rect.position.x + rect.size.x * 0.5 - label_width * 0.5,
		rect.end.y + 10.0
	)


func _content_rect(sprite: Sprite2D) -> Rect2:
	var tex_size: Vector2 = sprite.texture.get_size()
	var used: Rect2i = sprite.texture.get_image().get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		used = Rect2i(Vector2i.ZERO, Vector2i(tex_size))
	var scale := sprite.scale
	var content_size := Vector2(used.size) * scale
	var content_centre := Vector2(used.position) + Vector2(used.size) * 0.5
	var offset := (content_centre - tex_size * 0.5) * scale
	var centre := sprite.position + offset
	return Rect2(centre - content_size * 0.5, content_size)


#---------
# Selection
#---------

func select_item(index: int) -> void:
	if index < 0 or index >= items.size():
		return
	selected_index = index
	selection_changed.emit(items[selected_index]["name"])
	_update_hint()


func get_selected_item() -> Dictionary:
	if selected_index < 0 or selected_index >= items.size():
		return {}
	return items[selected_index]


func get_selected_name() -> String:
	var item := get_selected_item()
	return item.get("name", "")


# True once the player has clicked an item, so typing can be routed here.
func has_selection() -> bool:
	return not get_selected_item().is_empty()


# Clears the current selection and resets every label back to white, so the
# scene can be entered again from scratch.
func hide_selection() -> void:
	selected_index = -1
	for i in items.size():
		items[i]["typed"] = 0
		items[i]["completed"] = false
		_render_item(i)
	_update_hint()


#---------
# Typing
#---------

# Returns true when the character matched the next expected character.
func type_character(character: String) -> bool:
	var item := get_selected_item()
	if item.is_empty():
		return false
	if item["completed"]:
		return false

	var item_name: String = item["name"]
	var typed: int = item["typed"]
	if typed >= item_name.length():
		return false
	if item_name[typed] != character:
		return false

	item["typed"] = typed + 1
	if item["typed"] >= item_name.length():
		item["completed"] = true
		if not item["good"]:
			bad_item_typed.emit(item["name"])

	_render_item(selected_index)
	_update_hint()

	if _all_good_items_completed() and not _completion_emitted:
		_completion_emitted = true
		completed.emit()
	return true


func _all_good_items_completed() -> bool:
	for item in items:
		if item["good"] and not item["completed"]:
			return false
	return true


#---------
# Rendering
#---------

func _render_item(index: int) -> void:
	var item: Dictionary = items[index]
	var label: RichTextLabel = item["label"]
	if label == null:
		return
	var item_name: String = item["name"]
	var typed: int = item["typed"]
	var completed: bool = item["completed"]
	var good: bool = item["good"]

	var text := ""
	if completed and not good:
		# A bad item turns entirely red once it has been typed out.
		text = _colored(RED, item_name)
	else:
		if typed > 0:
			text += _colored(GREEN, item_name.substr(0, typed))
		if typed < item_name.length():
			text += _colored(WHITE, item_name.substr(typed))

	label.text = text


func _colored(color: Color, text: String) -> String:
	return "[color=#" + color.to_html(false) + "]" + text + "[/color]"


func _update_hint() -> void:
	if hint == null:
		return
	var item := get_selected_item()
	if item.is_empty():
		hint.text = "Objective: dress up to disguise as a human.
Click on the items to start typing."
		return
	if item["completed"]:
		if item["good"]:
			hint.text = "%s - done" % item["name"]
		else:
			hint.text = "%s - that gave you away!" % item["name"]
		return
	hint.text = "Type: %s" % item["name"]


#---------
# Transformation
#---------

# Plays the disguise sequence on the alien: first it hypnotises, then it
# transforms, and finally it settles on the human form. Emits
# `transform_finished` when the whole sequence is complete.
func play_transform() -> void:
	var alien := get_node_or_null("Alien") as AnimatedSprite2D
	if alien == null:
		transform_finished.emit()
		return
	alien.play("alien_hypnotize")
	await alien.animation_finished
	alien.play("alien_transform")
	await alien.animation_finished
	alien.play("alien_human_idle")
	transform_finished.emit()


#---------
# Input
#---------

func _unhandled_input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event == null:
		return
	if not mouse_event.pressed:
		return
	if mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	var index := item_at(mouse_event.position)
	if index >= 0:
		select_item(index)
		get_viewport().set_input_as_handled()


# Finds the clothing item under a screen position. Both the illustration and
# its label count as a hit.
func item_at(screen_position: Vector2) -> int:
	var world_position: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_position
	for i in items.size():
		var item: Dictionary = items[i]
		var label: RichTextLabel = item["label"]
		if label != null and label.get_global_rect().has_point(screen_position):
			return i
		if _content_rect(item["sprite"]).has_point(world_position):
			return i
	return -1
