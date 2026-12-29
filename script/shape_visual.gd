extends Sprite2D

@export var radius: float = 46.0
@export var color: Color = Color(1.0, 0.62, 0.54):
	set(value):
		color = value
		modulate = value

func _ready() -> void:
	modulate = color
