extends Area2D

@export var damage: int = 20
@export var fall_speed: float = 250.0
@export var fall_distance: float = 200.0
@export var trigger_delay: float = 0.3

@onready var detection = $DetectionArea

var falling: bool = false
var triggered: bool = false
var hit_player: bool = false
var start_y: float

func _ready():
	start_y = global_position.y
	monitoring = true
	detection.monitoring = true
	print("Spike trap ready!")

func _physics_process(delta):
	if not triggered:
		for body in detection.get_overlapping_bodies():
			if body.is_in_group("player"):
				triggered = true
				print("Player detected!")
				start_falling()
				break

	if falling:
		global_position.y += fall_speed * delta

		for body in get_overlapping_bodies():
			if body.is_in_group("player") and not hit_player:
				hit_player = true

				if body.has_method("take_damage"):
					body.take_damage(damage, true)

				queue_free()
				return

		if global_position.y - start_y >= fall_distance:
			queue_free()

func start_falling():
	await get_tree().create_timer(trigger_delay).timeout
	falling = true
	print("Spikes falling!")
