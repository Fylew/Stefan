extends Node2D
## Рисует фигуру (круг, квадрат, треугольник) с мягким объёмом и бликом.
## Живёт отдельным узлом Visual, чтобы squash не менял коллизию.

enum Shape { CIRCLE, SQUARE, TRIANGLE }

@export var shape: Shape = Shape.CIRCLE
@export var radius: float = 46.0
@export var color: Color = Color(1.0, 0.62, 0.54)

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	match shape:
		Shape.CIRCLE:
			_draw_circle_shape()
		Shape.SQUARE:
			_draw_square_shape()
		Shape.TRIANGLE:
			_draw_triangle_shape()

func _draw_circle_shape() -> void:
	# Основа и чуть сдвинутая тень вправо-вниз — даёт мягкий объём.
	draw_circle(Vector2.ZERO, radius, color, true, -1.0, true)
	draw_circle(
		Vector2(radius * 0.10, radius * 0.14),
		radius * 0.84,
		_shade_color(),
		true,
		-1.0,
		true
	)
	# Блик и тонкий контур.
	draw_circle(Vector2(-radius * 0.34, -radius * 0.38), radius * 0.22, Color(1.0, 1.0, 1.0, 0.55), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius - 1.0, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.22), 2.0, true)

func _draw_square_shape() -> void:
	var half := radius
	var rect := Rect2(-half, -half, half * 2.0, half * 2.0)
	draw_rect(rect, color, true, -1.0, true)
	# Затемнение ближе к правому-нижнему краю.
	var shade := Rect2(-half * 0.80, -half * 0.72, half * 1.72, half * 1.64)
	draw_rect(shade, _shade_color(), true, -1.0, true)
	# Блик и тонкий контур.
	draw_circle(Vector2(-half * 0.40, -half * 0.40), half * 0.15, Color(1.0, 1.0, 1.0, 0.5), true, -1.0, true)
	draw_rect(rect.grow(-1.0), Color(1.0, 1.0, 1.0, 0.22), false, 2.0, true)

func _draw_triangle_shape() -> void:
	var k := radius / 46.0
	var points := PackedVector2Array([Vector2(-48.0, 42.0) * k, Vector2(0.0, -46.0) * k, Vector2(48.0, 42.0) * k])
	draw_colored_polygon(points, color)
	# Тень: сдвинутый вправо-вниз уменьшенный треугольник.
	var shade := PackedVector2Array([Vector2(-38.0, 42.0) * k, Vector2(4.0, -28.0) * k, Vector2(48.0, 42.0) * k])
	draw_colored_polygon(shade, _shade_color())
	# Блик и тонкий контур.
	draw_circle(Vector2(-9.0, -22.0) * k, 7.0 * k, Color(1.0, 1.0, 1.0, 0.45), true, -1.0, true)
	var outline := PackedVector2Array([points[0], points[1], points[2], points[0]])
	draw_polyline(outline, Color(1.0, 1.0, 1.0, 0.22), 2.0, true)

func _shade_color() -> Color:
	return Color(color.r * 0.86, color.g * 0.86, color.b * 0.9, 1.0)
