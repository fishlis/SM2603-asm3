extends Control
@onready var textBox= $NinePatchRect/Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Rep$NinePatchRect/Labellace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func updateText(text: String) -> void: 
	textBox.text = text
