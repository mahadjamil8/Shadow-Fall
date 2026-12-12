extends CharacterBody2D

#@export var game_over_scene: PackedScene

@export var speed: float = 180.0
@export var jump_velocity: float = -350.0
@export var gravity: float = 980.0

@export var max_health: int = 100
@export var attack_damage: int = 25
@export var attack_range: float = 65.0

@export var stun_duration: float = 0.15
@export var invincibility_duration: float = 0.5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar = $HUD/HealthBar

var health: int
var dead: bool = false
var hurt: bool = false
var attacking: bool = false
var blocking: bool = false
var combo_step: int = 0
var combo_queued: bool = false

var stun_timer: float = 0.0
var invincibility_timer: float = 0.0


func _ready() -> void:
	health = max_health

	health_bar.max_value = max_health
	health_bar.value = health

	if not sprite.animation_finished.is_connected(_on_animation_finished):
		sprite.animation_finished.connect(_on_animation_finished)

	sprite.play("idle")
	add_to_group("player")


func _physics_process(delta: float) -> void:
	if dead:
		return

	invincibility_timer = maxf(0.0, invincibility_timer - delta)
	stun_timer = maxf(0.0, stun_timer - delta)

	if not is_on_floor():
		velocity.y += gravity * delta

	if hurt:
		if stun_timer > 0.0:
			velocity.x = 0
			move_and_slide()
			return
		else:
			hurt = false
			sprite.play("idle")

	var direction: float = 0.0

	if Input.is_key_pressed(KEY_A):
		direction -= 1.0

	if Input.is_key_pressed(KEY_D):
		direction += 1.0

	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	blocking = Input.is_action_pressed("Block")

	if Input.is_action_just_pressed("attack"):
		if not attacking:
			combo_step = 1
			_play_attack()
		elif combo_step < 3:
			combo_queued = true

	if blocking:
		velocity.x = 0.0
	else:
		velocity.x = direction * speed

	if Input.is_key_pressed(KEY_W) and is_on_floor() and not blocking:
		velocity.y = jump_velocity
		$JumpSound.play()

	if not attacking:
		if blocking:
			if sprite.animation != "Block":
				sprite.play("Block")

		elif not is_on_floor():
			if velocity.y < 0.0:
				if sprite.animation != "Jump_Start":
					sprite.play("Jump_Start")
			else:
				if sprite.animation != "Jump_fall":
					sprite.play("Jump_fall")

		elif direction != 0.0:
			if sprite.animation != "run":
				sprite.play("run")

		else:
			if sprite.animation != "idle":
				sprite.play("idle")

	
	move_and_slide()

	if is_on_floor() and abs(velocity.x) > 0 and not blocking and not attacking and not hurt:
		if not $WalkSound.playing:
			$WalkSound.play()
	else:
		$WalkSound.stop()


func _play_attack() -> void:
	attacking = true
	combo_queued = false
	sprite.play("Attack " + str(combo_step))
	$AttackSound.play()
	deal_damage()


func deal_damage() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):

		if not enemy.has_method("take_damage"):
			continue

		var enemy_sprite = enemy.get_node_or_null("AnimatedSprite2D")

		if enemy_sprite == null:
			continue

		var dx = enemy_sprite.global_position.x - sprite.global_position.x
		var dy = abs(enemy_sprite.global_position.y - sprite.global_position.y)

		var facing_enemy = (dx < 0 and sprite.flip_h) or (dx >= 0 and not sprite.flip_h)

		if abs(dx) <= attack_range and dy <= 60.0 and facing_enemy:
			enemy.take_damage(attack_damage)


func take_damage(amount: int, ignore_block: bool = false) -> void:
	if dead:
		return

	if blocking and not hurt and not ignore_block:
		$BlockSound.play()
		print("Attack blocked!")
		return

	if invincibility_timer > 0.0:
		return

	health = maxi(0, health - amount)
	health_bar.value = health

	print("Knight HP: ", health)

	if health <= 0:
		die()
		return

	invincibility_timer = invincibility_duration
	stun_timer = stun_duration

	hurt = true
	attacking = false
	blocking = false

	combo_step = 0
	combo_queued = false

	velocity.x = 0.0

	sprite.stop()
	sprite.play("Hurt")
	$HurtSound.play()


func take_lava_damage(amount: int) -> void:
	take_damage(amount, true)


func die() -> void:
	if dead:
		return

	dead = true
	hurt = false
	attacking = false
	blocking = false

	velocity = Vector2.ZERO

	remove_from_group("player")

	sprite.stop()
	sprite.play("Death")
	$DeathSound.play()

	await sprite.animation_finished

	var game_over = load("res://game_over.tscn").instantiate()
	get_tree().current_scene.add_child(game_over)
	get_tree().paused = true


func _on_animation_finished() -> void:
	if dead:
		return

	if hurt:
		return

	if not attacking:
		return

	if combo_queued and combo_step < 3:
		combo_step += 1
		_play_attack()
	else:
		attacking = false
		combo_step = 0
		combo_queued = false

		if Input.is_action_pressed("Block"):
			sprite.play("Block")
		else:
			sprite.play("idle")


func heal(amount: int) -> void:
	if dead:
		return

	health = mini(max_health, health + amount)
	health_bar.value = health

	print("Knight healed! HP: ", health)
