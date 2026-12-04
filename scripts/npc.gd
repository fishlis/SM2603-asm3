extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$human_fainting.hide()
	human_faint()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func human_idle() -> void:
	$AnimatedSprite2D.play("human")

func human_faint() -> void:
	$AnimatedSprite2D.play("human")
	await $AnimatedSprite2D.animation_looped
	$AnimatedSprite2D.hide()
	$human_fainting.show()
	$human_fainting.play("fainting")
	
	
func neighbor_idle() -> void:
	$AnimatedSprite2D.play("neighbor_idle")

func neighbor_walk() -> void:
	$AnimatedSprite2D.play("neighbor_walk")

func barista_idle() -> void:
	$AnimatedSprite2D.play("barista_idle")

func girl_idle() -> void:
	$AnimatedSprite2D.play("girl_idle")
	
func guy_idle() -> void:
	$AnimatedSprite2D.play("guy_idle")

func guy_walk() -> void:
	$AnimatedSprite2D.play("guy_walk")
	

	
		
