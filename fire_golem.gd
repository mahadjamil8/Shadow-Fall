extends CharacterBody2D

@export var speed: float = 30.0
@export var chase_speed: float = 45.0
@export var gravity: float = 980.0
@export var health: int = 100
@export var attack_damage: int = 15
@export var detection_range: float = 150.0
@export var attack_range: float = 35.0
@export var attack_cooldown: float = 3.0
@export var health_pickup: PackedScene

@onready var sprite = $AnimatedSprite2D
@onready var collision = $CollisionShape2D

# Sound effects
@onready var attack_sound = get_node_or_null("AttackSound")
@onready var walk_sound = get_node_or_null("WalkSound")
@onready var hurt_sound = get_node_or_null("HurtSound")
@onready var death_sound = get_node_or_null("DeathSound")

var player: Node2D
var direction: int = 1
var attacking: bool = false
var hurting: bool = false
var dead: bool = false
var cooldown: float = 0.0
var last_hit_frame: int = -1


func _ready():
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	sprite.play("idle")
	sprite.frame_changed.connect(_on_frame_changed)


func _physics_process(delta):
	if dead:
		stop_walk_sound()
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	cooldown = maxf(cooldown - delta, 0.0)

	if attacking or hurting:
		velocity.x = 0
		stop_walk_sound()
		move_and_slide()
		return

	if is_instance_valid(player):
		var player_sprite = player.get_node_or_null("AnimatedSprite2D")
		var target = player.global_position

		if player_sprite:
			target = player_sprite.global_position

		var distance = sprite.global_position.distance_to(target)

		if distance <= detection_range:
			direction = 1 if target.x > sprite.global_position.x else -1
			sprite.flip_h = direction > 0

			if distance <= attack_range:
				velocity.x = 0
				stop_walk_sound()

				if cooldown <= 0:
					attack()
				else:
					sprite.play("idle")

			elif ground_ahead(direction):
				velocity.x = direction * chase_speed
				sprite.play("walk")

			else:
				velocity.x = 0
				sprite.play("idle")

			move_and_slide()
			update_walk_sound()
			return

	if is_on_wall() or not ground_ahead(direction):
		direction *= -1

	sprite.flip_h = direction > 0

	if ground_ahead(direction):
		velocity.x = direction * speed
		sprite.play("walk")
	else:
		velocity.x = 0
		sprite.play("idle")

	move_and_slide()
	update_walk_sound()


func update_walk_sound():
	if not is_instance_valid(walk_sound):
		return

	if is_on_floor() and abs(velocity.x) > 0 and not attacking and not hurting and not dead:
		if not walk_sound.playing:
			walk_sound.play()
	else:
		walk_sound.stop()


func stop_walk_sound():
	if is_instance_valid(walk_sound):
		walk_sound.stop()


func ground_ahead(dir: int) -> bool:
	if not is_on_floor():
		return true

	var shape = collision.shape as CapsuleShape2D

	var feet = collision.to_global(
		Vector2(
			dir * (shape.radius + 5),
			shape.height / 2.0 - 2
		)
	)

	var query = PhysicsRayQueryParameters2D.create(
		feet,
		feet + Vector2(0, 12),
		1
	)

	query.exclude = [get_rid()]

	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func attack():
	attacking = true
	last_hit_frame = -1
	cooldown = attack_cooldown
	velocity.x = 0

	stop_walk_sound()

	sprite.play("attack")

	if is_instance_valid(attack_sound):
		attack_sound.play()

	await sprite.animation_finished

	if is_instance_valid(attack_sound):
		attack_sound.stop()

	if not dead and not hurting:
		attacking = false
		sprite.play("idle")


func _on_frame_changed():
	if dead or hurting or not attacking:
		return

	if sprite.animation != "attack":
		return

	if sprite.frame != 3 and sprite.frame != 6:
		return

	if sprite.frame == last_hit_frame:
		return

	last_hit_frame = sprite.frame

	if is_instance_valid(player):
		var player_sprite = player.get_node_or_null("AnimatedSprite2D")
		var target = player.global_position

		if player_sprite:
			target = player_sprite.global_position

		if sprite.global_position.distance_to(target) <= attack_range + 10:
			if player.has_method("take_damage"):
				player.take_damage(attack_damage)


func take_damage(amount: int):
	if dead:
		return

	health -= amount
	print("Fire Golem HP: ", health)

	if health <= 0:
		die()
		return

	if hurting:
		return

	hurting = true
	attacking = false
	velocity.x = 0

	stop_walk_sound()

	if is_instance_valid(attack_sound):
		attack_sound.stop()

	sprite.play("hurt")

	if is_instance_valid(hurt_sound):
		hurt_sound.play()

	await sprite.animation_finished

	if not dead:
		hurting = false
		sprite.play("idle")


func die():
	dead = true
	attacking = false
	velocity = Vector2.ZERO

	stop_walk_sound()

	if is_instance_valid(attack_sound):
		attack_sound.stop()

	if is_instance_valid(hurt_sound):
		hurt_sound.stop()

	collision.set_deferred("disabled", true)

	sprite.play("death")

	if is_instance_valid(death_sound):
		death_sound.play()

	await sprite.animation_finished

	drop_health()
	sprite.hide()

	if is_instance_valid(death_sound):
		if death_sound.playing:
			await death_sound.finished

	queue_free()


func drop_health():
	if health_pickup == null:
		return

	var pickup = health_pickup.instantiate()
	get_parent().add_child(pickup)
	pickup.global_position = collision.global_position
