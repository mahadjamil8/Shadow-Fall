extends Area2D

@export var damage: int = 10
@export var damage_interval: float = 1.0

var cooldown: float = 0.0

func _physics_process(delta):
	cooldown -= delta

	if cooldown > 0:
		return

	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			if body.has_method("take_lava_damage"):
				body.take_lava_damage(damage)
				cooldown = damage_interval
