extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func use_background_scene(scene_name) -> void: 
	for child in get_children():
		if child.name != "WhiteBG":
			child.visible = false
	var scene := get_node_or_null(scene_name)
	if scene:
		scene.visible = true
		
		#Apartment Scene 2 Door Open(true)/Closed(false)
		if scene_name == "ApartmentSc2":
			set_door_state(true)
		else:
			set_door_state(false)
	else:
		push_error("Background scene not found: " + scene_name)
		
		
#Apartment Scene 2 Door Open(true)/Closed(false)
func set_door_state(is_open: bool) -> void:
	var doorOpen := get_node_or_null("ApartmentSc2/OpenDoor")
	if doorOpen:
		doorOpen.visible = is_open # Open: true | Closed: false 
