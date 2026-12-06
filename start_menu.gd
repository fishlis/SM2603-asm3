extends CanvasLayer

signal start_pressed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Tutorial.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_btn_pressed() -> void:
	start_pressed.emit()


func _on_how_to_play_pressed() -> void:
	$Tutorial.show()


func _on_button_pressed() -> void:
	$Tutorial.hide()
