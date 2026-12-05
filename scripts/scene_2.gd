extends Node2D

#---------
# The scene 2 level (scenes/scene_2.tscn).
#
# Holds the apartment background and the characters. When the conversation with
# the neighbour is over, she walks off to the left and leaves the scene. A new
# character (the guy) then walks in from the right, stops where the neighbour
# was standing, and waits to talk to the player.
#---------

signal walk_away_finished
signal guy_arrived

# How far to the left of the screen a character has to get before she is gone.
const EXIT_X := -170.0
# Pixels per second they walk.
const WALK_SPEED := 230.0

# The spot the neighbour was standing at, and where the guy stops.
const NEIGHBOR_X := 782.0
# Where the guy walks in from, off the right edge of the screen.
const GUY_START_X := 1250.0
# Pixels per second the guy walks.
const GUY_WALK_SPEED := 230.0

@onready var neighbor: AnimatedSprite2D = $Neighbor
@onready var guy: AnimatedSprite2D = $Guy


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

# Walks the guy in from the right and stops him where the neighbour was
# standing, then switches him to the idle animation.
func guy_walk_in() -> void:
	if guy == null:
		guy_arrived.emit()
		return

	guy.visible = true
	guy.position.x = GUY_START_X
	guy.play("guy_walk")

	var distance: float = GUY_START_X - NEIGHBOR_X
	var duration: float = maxf(distance / GUY_WALK_SPEED, 0.1)

	var tween := create_tween()
	tween.tween_property(guy, "position:x", NEIGHBOR_X, duration)
	await tween.finished

	# He has arrived: stop walking and idle in place.
	guy.play("guy_idle")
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
	guy.position.x = GUY_START_X
	guy.visible = false
	guy.play("guy_idle")


#---------
# Scene Reset
#---------

# Puts both characters back at their starting positions.
func reset_characters() -> void:
	reset_neighbor()
	reset_guy()
