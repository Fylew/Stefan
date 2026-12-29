extends Control
## Главное меню: «Новая игра» открывает уровень, «Выход» закрывает игру.

@onready var new_game_button: Button = %NewGameButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	new_game_button.grab_focus()

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scens/level.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
