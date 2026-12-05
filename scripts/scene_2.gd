extends Node2D

#---------
# The scene 2 level (scenes/scene_2.tscn).
#
# Holds the apartment background and the neighbour. When the conversation with
# the neighbour is over, she walks off to the left and leaves the scene.
#---------

signal walk_away_finished

# How far to the left of the screen she has to get before she is gone.
const EXIT_X := -170.0
# Pixels per second she walks.
const WALK_SPEED := 230.0

@onready var neighbor: AnimatedSprite2D = $Neighbor


func _ready() -> void:
	pass


#---------
# Walk Away
#---------

# Plays the walk animation and moves the neighbour to the left until she has
# left the scene. Emits `walk_away_finished` when she is gone.
func walk_away() -> void:
	if neighbor == null:
		walk_away_finished.emit()
		return

	neighbor.show()
	neighbor.play("neighbor_walk")

	var distance: float = neighbor.position.x - EXIT_X
	var duration: float = maxf(distance / WALK_SPEED, 0.1)

	var tween := create_tween()
	tween.tween_property(neighbor, "position:x", EXIT_X, duration)
	await tween.finished

	neighbor.visible = false
	walk_away_finished.emit()


# Puts the neighbour back at her starting spot, ready for the scene again.
func reset_neighbor() -> void:
	if neighbor == null:
		return
	neighbor.position.x = 782.0
	neighbor.visible = true
	neighbor.play("neighbor_idle")
