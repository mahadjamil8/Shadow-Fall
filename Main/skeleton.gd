extends CharacterBody2D

@export var speed: float = 35.0
@export var chase_speed: float = 65.0
@export var patrol_distance: float = 80.0
@export var detection_range: float = 150.0
@export var attack_range: float = 60.0
@export var attack_cooldown: float = 1.0
@export var attack_speed: float = 1.3
@export var vertical_attack_range: float = 20.0
@export var dead_zone: float = 10.0

@export var max_health: int = 100
@export var attack_damage: int = 5
@export var health_pickup: PackedScene
@export var heart_offset: Vector2 = Vector2(0, -40)

var health: int
var direction: float = 1.0
var start_x: float
var attacking: bool = false
var cooldown_timer: float = 0.0
var hurt: bool = false
var dead: bool = false
var first_hit: bool = false
var second_hit: bool = false
var ledge_offset: float

@onready var sprite = $AnimatedSprite2D
@onready var ledge_check = $LedgeCheck
@onready var body_shape = $CollisionShape2D

@onready var attack_sound = get_node_or_null("AttackSound")
@onready var walk_sound = get_node_or_null("WalkSound")
@onready var hurt_sound = get_node_or_null("HurtSound")
@onready var death_sound = get_node_or_null("DeathSound")


func _ready():
	health = max_health
	start_x = global_position.x
	add_to_group("enemies")

	ledge_offset = absf(ledge_check.position.x - body_shape.position.x)

	sprite.sprite_frames.set_animation_loop("attack", false)
	sprite.sprite_frames.set_animation_loop("hurt", false)
	sprite.sprite_frames.set_animation_loop("death", false)

	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)

	sprite.play("walk")


func play_sound(sound):
	if is_instance_valid(sound):
		sound.play()


func stop_sound(sound):
	if is_instance_valid(sound):
		sound.stop()


func _physics_process(delta):
	if dead:
		return

	cooldown_timer = maxf(0.0, cooldown_timer - delta)

	if not is_on_floor():
		velocity += get_gravity() * delta

	if attacking or hurt:
		stop_sound(walk_sound)
		velocity.x = 0
		move_and_slide()
		return

	var player = get_tree().get_first_node_in_group("player")

	if is_instance_valid(player):
		var player_sprite = player.get_node_or_null("AnimatedSprite2D")

		if player_sprite == null:
			stop_sound(walk_sound)
			return

		var dx = player_sprite.global_position.x - sprite.global_position.x
		var dy = abs(player_sprite.global_position.y - sprite.global_position.y)
		var distance = abs(dx)

		if distance <= attack_range and dy <= vertical_attack_range:

			if abs(dx) > dead_zone:
				sprite.flip_h = dx < 0

			velocity.x = 0
			stop_sound(walk_sound)

			if cooldown_timer <= 0:
				attacking = true
				first_hit = false
				second_hit = false

				sprite.stop()
				sprite.play("attack", attack_speed)
			else:
				sprite.play("idle")

		elif distance <= detection_range and dy <= 100.0:

			if abs(dx) <= dead_zone:
				velocity.x = 0
				sprite.play("idle")
			else:
				direction = sign(dx)
				sprite.flip_h = direction < 0

				if ground_ahead(direction):
					velocity.x = direction * chase_speed
					sprite.play("walk")
				else:
					velocity.x = 0
					sprite.play("idle")

		else:
			patrol()
	else:
		patrol()

	move_and_slide()

	# Walking sound
	if is_instance_valid(walk_sound):
		if is_on_floor() and abs(velocity.x) > 0 and not attacking and not hurt:
			if not walk_sound.playing:
				walk_sound.play()
		else:
			walk_sound.stop()


func ground_ahead(move_direction: float) -> bool:
	if not is_on_floor():
		return false

	ledge_check.position.x = body_shape.position.x + ledge_offset * move_direction
	ledge_check.force_raycast_update()

	return ledge_check.is_colliding()


func patrol():
	if global_position.x >= start_x + patrol_distance:
		direction = -1.0
	elif global_position.x <= start_x - patrol_distance:
		direction = 1.0

	if is_on_wall() or not ground_ahead(direction):
		direction *= -1.0

	if ground_ahead(direction):
		velocity.x = direction * speed
		sprite.flip_h = direction < 0
		sprite.play("walk")
	else:
		velocity.x = 0
		sprite.play("idle")


func _on_frame_changed():
	if dead or hurt or not attacking:
		return

	if sprite.animation != "attack":
		return

	if sprite.frame == 4 and not first_hit:
		first_hit = true
		play_sound(attack_sound)
		deal_damage()

	elif sprite.frame == 8 and not second_hit:
		second_hit = true
		play_sound(attack_sound)
		deal_damage()


func deal_damage():
	var player = get_tree().get_first_node_in_group("player")

	if not is_instance_valid(player):
		return

	var player_sprite = player.get_node_or_null("AnimatedSprite2D")

	if player_sprite == null:
		return

	var dx = player_sprite.global_position.x - sprite.global_position.x
	var dy = abs(player_sprite.global_position.y - sprite.global_position.y)

	var facing_player = (dx < 0 and sprite.flip_h) or (dx >= 0 and not sprite.flip_h)

	if abs(dx) <= attack_range and dy <= vertical_attack_range and facing_player:
		if player.has_method("take_damage"):
			player.take_damage(attack_damage)


func take_damage(amount: int):
	if dead:
		return

	health = maxi(0, health - amount)
	print("Skeleton HP: ", health)

	if health <= 0:
		die()
		return

	attacking = false
	hurt = true
	velocity.x = 0
	cooldown_timer = attack_cooldown

	stop_sound(walk_sound)
	stop_sound(attack_sound)
	play_sound(hurt_sound)

	sprite.stop()
	sprite.play("hurt")


func die():
	if dead:
		return

	dead = true
	attacking = false
	hurt = false
	velocity = Vector2.ZERO

	stop_sound(walk_sound)
	stop_sound(attack_sound)
	stop_sound(hurt_sound)
	play_sound(death_sound)

	remove_from_group("enemies")
	body_shape.set_deferred("disabled", true)

	drop_health()

	sprite.stop()
	sprite.play("death")


func drop_health():
	if health_pickup == null:
		return

	var heart = health_pickup.instantiate()
	get_parent().add_child(heart)
	heart.global_position = body_shape.global_position + heart_offset


func _on_animation_finished():
	if sprite.animation == "death":
		sprite.hide()

		if is_instance_valid(death_sound):
			if death_sound.playing:
				await death_sound.finished

		queue_free()

	elif sprite.animation == "hurt":
		hurt = false
		sprite.play("idle")

	elif sprite.animation == "attack":
		attacking = false
		cooldown_timer = attack_cooldown
		sprite.play("idle")
