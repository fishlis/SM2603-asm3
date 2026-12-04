extends Control
@onready var textBox= $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	textBox.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func updateText(text: String) -> void: 
	textBox.text = text
	textBox.show()
