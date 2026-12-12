extends CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	$RestartButton.pressed.connect(_on_restart_pressed)
	$MainMenuButton.pressed.connect(_on_main_menu_pressed)

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
