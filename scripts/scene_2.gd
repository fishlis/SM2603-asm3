extends Node2D

#---------
# The scene 2 level (scenes/scene_2.tscn).
#
# Holds the apartment background and the characters. Each one walks off to the
# left when their conversation is over, and the next one walks in from the
# right and takes their place:
#   neighbour -> guy -> neighbour2
#---------

signal walk_away_finished
signal guy_arrived
signal neighbor3_arrived

# How far to the left of the screen a character has to get before she is gone.
const EXIT_X := -170.0
# Pixels per second they walk.
const WALK_SPEED := 230.0

# The spot the characters stand at, and where each new one stops.
const NEIGHBOR_X := 782.0
# Where they walk in from, off the right edge of the screen.
const START_X := 1250.0
# Pixels per second they walk.
const WALK_IN_SPEED := 230.0

@onready var neighbor: AnimatedSprite2D = $Neighbor
@onready var guy: AnimatedSprite2D = $Guy
@onready var neighbor3: AnimatedSprite2D = $Neighbor3


func _ready() -> void:
	pass


#---------
# Neighbour
#---------

# Plays the walk animation and moves the neighbour to the left until she has
# left the scene. Emits `walk_away_finished` when she is gone.
func walk_away() -> void:
	if neighbor == null:
		walk_away_finished.emit()
		return

	await _walk_off_left(neighbor, "neighbor_walk")
	neighbor.visible = false
	walk_away_finished.emit()


# Walks a character to the left until it has left the screen.
func _walk_off_left(character: AnimatedSprite2D, animation: String) -> void:
	character.show()
	character.play(animation)

	var distance: float = character.position.x - EXIT_X
	var duration: float = maxf(distance / WALK_SPEED, 0.1)

	var tween := create_tween()
	tween.tween_property(character, "position:x", EXIT_X, duration)
	await tween.finished


# Puts the neighbour back at her starting spot, ready for the scene again.
func reset_neighbor() -> void:
	if neighbor == null:
		return
	neighbor.position.x = NEIGHBOR_X
	neighbor.visible = true
	neighbor.play("neighbor_idle")


#---------
# Guy
#---------

# Walks a character in from the right and stops them where the previous
# character was standing, then switches them to the idle animation.
func _walk_in_from_right(character: AnimatedSprite2D, walk_animation: String, idle_animation: String) -> void:
	character.visible = true
	character.position.x = START_X
	character.play(walk_animation)

	var distance: float = START_X - NEIGHBOR_X
	var duration: float = maxf(distance / WALK_IN_SPEED, 0.1)

	var tween := create_tween()
	tween.tween_property(character, "position:x", NEIGHBOR_X, duration)
	await tween.finished

	# They have arrived: stop walking and idle in place.
	character.play(idle_animation)


# Walks the guy in from the right and stops him where the neighbour was
# standing, then switches him to the idle animation.
func guy_walk_in() -> void:
	if guy == null:
		guy_arrived.emit()
		return

	await _walk_in_from_right(guy, "guy_walk", "guy_idle")
	guy_arrived.emit()


# Plays the walk animation and moves the guy to the left until he has left
# the scene.
func guy_walk_away() -> void:
	if guy == null:
		return

	await _walk_off_left(guy, "guy_walk")
	guy.visible = false


# Puts the guy back off-screen, ready for the scene to start again.
func reset_guy() -> void:
	if guy == null:
		return
	guy.position.x = START_X
	guy.visible = false
	guy.play("guy_idle")


#---------
# Third Character (the second neighbour)
#---------

# Walks the second neighbour in from the right and stops her where the guy was
# standing, then switches her to the idle animation.
func neighbor3_walk_in() -> void:
	if neighbor3 == null:
		neighbor3_arrived.emit()
		return

	await _walk_in_from_right(neighbor3, "neighbor_walk", "neighbor_idle")
	neighbor3_arrived.emit()


# Plays the walk animation and moves the second neighbour to the left until
# she has left the scene.
func neighbor3_walk_away() -> void:
	if neighbor3 == null:
		return

	await _walk_off_left(neighbor3, "neighbor_walk")
	neighbor3.visible = false


# Puts the second neighbour back off-screen, ready for the scene again.
func reset_neighbor3() -> void:
	if neighbor3 == null:
		return
	neighbor3.position.x = START_X
	neighbor3.visible = false
	neighbor3.play("neighbor_idle")


#---------
# Scene Reset
#---------

# Puts every character back at their starting position.
func reset_characters() -> void:
	reset_neighbor()
	reset_guy()
	reset_neighbor3()
