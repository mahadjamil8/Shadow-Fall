extends Node2D

@export var exit_distance: float = 30.0
@export var open_sound_offset: float = 0.0
@export var close_sound_offset: float = 0.0

@onready var sprite = $AnimatedSprite2D
@onready var open_sound = get_node_or_null("OpenSound")
@onready var close_sound = get_node_or_null("CloseSound")

func _ready():
	await get_tree().process_frame

	var player = get_tree().get_first_node_in_group("player")

	if player == null:
		return

	player.hide()
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO

	# Open portal and play sound
	sprite.play("open")

	if open_sound:
		open_sound.play(open_sound_offset)

	await sprite.animation_finished

	# Stop opening sound
	if open_sound:
		open_sound.stop()

	# Portal idle animation
	sprite.play("idle")

	player.show()

	var player_sprite = player.get_node("AnimatedSprite2D")
	player_sprite.flip_h = false
	player_sprite.play("run")

	var tween = create_tween()
	tween.tween_property(
		player,
		"global_position",
		player.global_position + Vector2(exit_distance, 0),
		0.5
	)

	await tween.finished

	player_sprite.play("idle")

	# Close portal and play sound
	sprite.play("close")

	if close_sound:
		close_sound.play(close_sound_offset)

	await sprite.animation_finished

	# Stop all portal sounds immediately
	if open_sound:
		open_sound.stop()

	if close_sound:
		close_sound.stop()

	# Remove portal and restore player movement
	sprite.hide()
	player.set_physics_process(true)

	queue_free()
