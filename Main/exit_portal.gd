extends Area2D

@export var next_level: PackedScene
@export var activation_distance: float = 100.0
@export var entry_height: float = -5.0
@export var open_sound_offset: float = 1.5
@export var close_sound_offset: float = 0.0

@onready var sprite = $AnimatedSprite2D
@onready var open_sound = get_node_or_null("OpenSound")
@onready var close_sound = get_node_or_null("CloseSound")

var opened: bool = false
var opening: bool = false
var transitioning: bool = false

func _ready():
	sprite.hide()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _process(_delta):
	if opened or opening or transitioning:
		return

	var player = get_tree().get_first_node_in_group("player")

	if player == null:
		return

	var player_sprite = player.get_node("AnimatedSprite2D")

	if player_sprite.global_position.distance_to(sprite.global_position) <= activation_distance:
		open_portal()

func open_portal():
	opening = true

	sprite.show()
	sprite.play("open")

	# Opening sound
	if open_sound:
		open_sound.play(open_sound_offset)

	await sprite.animation_finished

	if open_sound:
		open_sound.stop()

	sprite.play("idle")

	opened = true
	opening = false

	for body in get_overlapping_bodies():
		_on_body_entered(body)

func _on_body_entered(body):
	if not opened or transitioning:
		return

	if not body.is_in_group("player"):
		return

	transitioning = true

	body.set_physics_process(false)
	body.velocity = Vector2.ZERO

	# Stop Knight walking sound
	var walk_sound = body.get_node_or_null("WalkSound")

	if walk_sound:
		walk_sound.stop()

	var player_sprite = body.get_node("AnimatedSprite2D")

	var offset = sprite.global_position - player_sprite.global_position

	player_sprite.flip_h = offset.x < 0
	player_sprite.play("run")

	var tween = create_tween()

	tween.tween_property(
		body,
		"global_position",
		body.global_position + offset + Vector2(0, entry_height),
		0.5
	)

	await tween.finished

	player_sprite.play("idle")

	var fade = create_tween()

	fade.tween_property(
		player_sprite,
		"modulate:a",
		0.0,
		0.4
	)

	await fade.finished

	# Close portal
	sprite.play("close")

	if close_sound:
		close_sound.play(close_sound_offset)

	await sprite.animation_finished

	# Stop all portal sounds
	if open_sound:
		open_sound.stop()

	if close_sound:
		close_sound.stop()

	sprite.hide()

	# Transition to next level
	if next_level != null:
		get_tree().change_scene_to_packed(next_level)
	else:
		print("Level completed!")
		queue_free()
