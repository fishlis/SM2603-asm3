extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$human_fainting.hide()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func play_human_idle() -> void:
	$AnimatedSprite2D.play("human")

func play_human_faint() -> void:
	$AnimatedSprite2D.play("human")
	await $AnimatedSprite2D.animation_looped
	$AnimatedSprite2D.hide()
	$human_fainting.show()
	$human_fainting.play("fainting")
	
	
func play_neighbor_idle() -> void:
	$AnimatedSprite2D.play("neighbor_idle")

func play_neighbor_walk() -> void:
	$AnimatedSprite2D.play("neighbor_walk")

func play_barista_idle() -> void:
	$AnimatedSprite2D.play("barista_idle")

func play_girl_idle() -> void:
	$AnimatedSprite2D.play("girl_idle")
	
func play_guy_idle() -> void:
	$AnimatedSprite2D.play("guy_idle")

func play_guy_walk() -> void:
	$AnimatedSprite2D.play("guy_walk")
	

	
		
