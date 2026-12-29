extends Control
## Декоративный фон меню: мягкие пастельные круги, медленно дрейфующие по экрану.

# [доля X, доля Y, радиус, цвет, фаза, скорость]
const CIRCLES: Array = [
	[0.10, 0.20, 170.0, Color(1.0, 0.62, 0.54, 0.10), 0.0, 0.30],
	[0.86, 0.16, 120.0, Color(0.49, 0.87, 0.71, 0.10), 1.3, 0.42],
	[0.78, 0.78, 210.0, Color(0.63, 0.58, 0.95, 0.09), 2.4, 0.24],
	[0.20, 0.82, 130.0, Color(0.49, 0.75, 0.98, 0.10), 3.1, 0.36],
	[0.50, 0.12, 70.0, Color(1.0, 0.82, 0.55, 0.10), 4.0, 0.50],
	[0.36, 0.62, 90.0, Color(1.0, 0.62, 0.54, 0.07), 5.2, 0.33],
	[0.66, 0.40, 60.0, Color(0.49, 0.87, 0.71, 0.09), 0.7, 0.44],
]

var _time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	for c in CIRCLES:
		var phase: float = c[4]
		var speed: float = c[5]
		var pos := Vector2(c[0] * size.x, c[1] * size.y)
		pos += Vector2(sin(_time * speed + phase), cos(_time * speed * 0.8 + phase)) * 26.0
		draw_circle(pos, c[2], c[3], true, -1.0, true)
