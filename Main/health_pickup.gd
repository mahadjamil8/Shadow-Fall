extends Area2D

@export var heal_amount: int = 10

@onready var sprite = $AnimatedSprite2D
@onready var pickup_sound = get_node_or_null("PickupSound")

var collected: bool = false


func _ready():
	sprite.play("idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body):
	if collected:
		return

	if body.is_in_group("player"):
		if body.has_method("heal"):
			collected = true

			body.heal(heal_amount)

			sprite.hide()
			set_deferred("monitoring", false)

			if is_instance_valid(pickup_sound):
				pickup_sound.play()
				await pickup_sound.finished

			queue_free()
