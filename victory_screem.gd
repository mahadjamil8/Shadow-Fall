extends CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = false

	$RestartButton.pressed.connect(_on_play_again)
	$MainMenuButton.pressed.connect(_on_main_menu)

func _on_play_again():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://level_1.tscn")

func _on_main_menu():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
