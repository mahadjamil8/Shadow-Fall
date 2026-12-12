extends Control

@export var first_level: PackedScene

func _ready():
	$PlayButton.pressed.connect(_on_play_pressed)
	$QuitButton.pressed.connect(_on_quit_pressed)

func _on_play_pressed():
	if first_level != null:
		get_tree().change_scene_to_packed(first_level)

func _on_quit_pressed():
	get_tree().quit()
